// Run after the game and its Worker have been built. Use disposable offline profiles only.
import {createRequire} from 'node:module'
import assert from 'node:assert/strict'
import {existsSync,readFileSync,readdirSync} from 'node:fs'
import {DatabaseSync} from 'node:sqlite'
import worker from '../../experiments/extraction/dist/server/index.js'

const {chromium}=createRequire(import.meta.url)('playwright')
const executablePath=process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH||chromium.executablePath()
assert.ok(existsSync(executablePath),'Supply a locally installed Chromium binary')
const base='https://extraction-london.goofypond65536.chatgpt.site'
const db=new DatabaseSync(':memory:')
const migrations=new URL('../../experiments/extraction/drizzle/',import.meta.url)
for(const f of readdirSync(migrations).filter(f=>f.endsWith('.sql')).sort())
 db.exec(readFileSync(new URL(f,migrations),'utf8'))
const DB={prepare(query){
 const sql=db.prepare(query)
 const bind=(...args)=>({
  bind,async first(){return sql.get(...args)},async all(){return {results:sql.all(...args)}},
  async run(){return {success:true,meta:{changes:sql.run(...args).changes}}}
 })
 return bind()
}}
const browser=await chromium.launch({executablePath,args:['--disable-webgl']})
try {
 const profile=()=>browser.newContext({offline:true,serviceWorkers:'block',viewport:{width:640,height:420}})
 const context=await profile()
 const routes=[]
 const routeWorker=async route=>{
  const req=route.request(),u=new URL(req.url())
  if(u.origin!==base)return route.abort()
  const result=await worker.fetch(new Request(req.url(),{method:req.method(),headers:req.headers(),body:req.postDataBuffer()}),{DB})
  routes.push([u.pathname,result.status])
  await route.fulfill({status:result.status,headers:Object.fromEntries(result.headers),body:Buffer.from(await result.arrayBuffer())})
 }
 await context.route('**/*',routeWorker)
 const page=await context.newPage()
 page.setDefaultTimeout(45000)
 const errors=[]
 page.on('pageerror',err=>{if(!errors.length)console.error(err.stack);errors.push(err.message)})
 const cdp=await context.newCDPSession(page)
 await cdp.send('WebAuthn.enable')
 await cdp.send('WebAuthn.addVirtualAuthenticator',{options:{
  protocol:'ctap2',transport:'internal',hasResidentKey:true,hasUserVerification:true,
  isUserVerified:true,automaticPresenceSimulation:true
 }})
 await page.goto(base+'/')
 assert.equal(routes.filter(([path])=>path==='/challenge').length,0)
 await page.click('#standings')
 await page.locator('#account-alias').fill('Synthetic test')
 await page.locator('form button[type=submit]').click()
 await page.locator('.arc-empty').waitFor()
 assert.equal(db.prepare('SELECT count(*) AS n FROM players').get().n,1)
 assert.equal(db.prepare('SELECT count(*) AS n FROM scores').get().n,0)
 await page.locator('.arc-back').click()
 await page.keyboard.press('Escape')
 await page.locator('#options').waitFor({timeout:5000})
 await page.keyboard.press('Escape')
 await page.click('#deploy')
 await page.locator('#kits').waitFor({timeout:5000}).catch(async err=>{console.error((await page.locator('body').innerText()).slice(0,300));throw err})
 assert.match(await page.locator('#kits').innerText(),/1000 TO .1 SLOT/)
 assert.equal(await page.locator('#shieldHUD .shieldSlot').count(),4)

 try {
  await page.locator('#alias').fill('Synthetic test',{timeout:180000})
 }catch(error){
  console.error(errors.slice(0,5),await page.locator('body').innerText())
  throw error
 }
 await page.locator('[value=global]').click()
 try {
  await page.locator('.arc-global').waitFor({timeout:10000})
 }catch(e){
  console.error(routes,errors,await page.locator('#saved').allTextContents())
  throw e
 }
 assert.equal(db.prepare('SELECT count(*) AS n FROM players').get().n,1)
 assert.equal(db.prepare('SELECT count(*) AS n FROM scores').get().n,1)
 assert.equal(db.prepare('SELECT count(*) AS n FROM challenges').get().n,0)
 await context.clearCookies()
 await page.evaluate(()=>localStorage.clear())
 await page.reload()
 await page.click('#standings')
 await page.click('#browse-public')
 await page.locator('.arc-name').first().waitFor()
 assert.equal(await page.locator('.arc-name').first().innerText(),'Synthetic test')
 assert.equal(await page.locator('.arc-global').count(),1)
 await context.close()
 const clean=await profile()
 await clean.route('**/*',routeWorker)
 const visitor=await clean.newPage()
 visitor.on('pageerror',err=>errors.push(err.message))
 await visitor.goto(base+'/')
 await visitor.click('#standings')
 await visitor.click('#browse-public')
 await visitor.locator('.arc-leader').waitFor()
 assert.equal(await visitor.locator('.arc-leader .arc-name').innerText(),'Synthetic test')
 assert.equal(await visitor.locator('.arc-local').count(),0)
 await visitor.click('.arc-open')
 assert.match(await visitor.locator('.arc-report').innerText(),/Total XP/i)
 const rank=visitor.locator('[data-metric=kills]')
 await rank.filter({hasText:'#1'}).waitFor()
 await rank.click()
 await visitor.locator('.arc-leader .arc-name').waitFor()
 assert.equal(await visitor.locator('.arc-leader .arc-name').innerText(),'Synthetic test')
 await visitor.keyboard.press('Escape')
 await visitor.keyboard.press('Escape')
 assert.equal(await visitor.locator('.arc-global').count(),1)
 assert.deepEqual(errors,[])
 console.log('PASS: offline bundle, guest deploy, death, passkey, account enrollment, one ranked write, clean-storage and category/independent profile reads',browser.version())
}finally{
 await browser.close()
 db.close()
}
