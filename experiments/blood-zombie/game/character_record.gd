class_name CharacterRecord
extends RefCounted
## Versioned, deterministic appearance and independent identity. Local records
## detect accidental modification; hashes are not authentication or signatures.
const SCHEMA := 1
const RIG := "bz01-segmented-v1"
const DIRECTORY := "user://characters"
const COLOR_FIELDS := ["skin","hair","eyes","shirt","pants","boots"]
const LIMITS := {
    "pallor": [0,100], "height": [85,115], "build": [75,130],
    "head_width": [80,125], "jaw_width": [75,125], "nose_width": [65,135],
    "eye_spacing": [75,125]
}
const HAIR_STYLES := ["patchy","bald","buzz","short"]
const COMPLEXIONS := ["neutral","cool","olive"]
const REGIONS := ["head","neck","chest","abdomen","pelvis",
    "left_shoulder","left_upper_arm","left_forearm","left_hand","left_thigh","left_shin","left_foot",
    "right_shoulder","right_upper_arm","right_forearm","right_hand","right_thigh","right_shin","right_foot"]

static func defaults() -> Dictionary:
    return {
        "skin": "a69578", "pallor": 67, "complexion": "olive",
        "hair": "4b5046", "hair_style": "patchy", "eyes": "796e47",
        "shirt": "394c4b", "pants": "4b4a53", "boots": "222a2b",
        "height": 100, "build": 100, "head_width": 100, "jaw_width": 100,
        "nose_width": 100, "eye_spacing": 100
    }

static func is_hex(value: Variant, length: int) -> bool:
    if typeof(value)!=TYPE_STRING or value.length()!=length or value!=value.to_lower():
        return false
    for c in value:
        if not "0123456789abcdef".contains(c):
            return false
    return true

static func integer(value: Variant, lo: int, hi: int) -> bool:
    if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT:
        return false
    return is_finite(float(value)) and float(value)>=lo and float(value)<=hi and float(value)==floorf(float(value))

static func normalize(raw: Variant) -> Dictionary:
    if typeof(raw)!=TYPE_DICTIONARY or raw.size()!=defaults().size():
        return {}
    var result: Dictionary = {}
    for key in COLOR_FIELDS:
        if not is_hex(raw.get(key),6): return {}
        result[key]=raw[key]
    for key in LIMITS:
        if not integer(raw.get(key),LIMITS[key][0],LIMITS[key][1]): return {}
        result[key]=int(raw[key])
    if not HAIR_STYLES.has(raw.get("hair_style")) or not COMPLEXIONS.has(raw.get("complexion")):
        return {}
    result.hair_style=raw.hair_style
    result.complexion=raw.complexion
    return result

static func canonical(value: Variant) -> String:
    # Fixed schema, sorted keys, no floats in the appearance contract.
    return JSON.stringify(value,"",true)

static func appearance_hash(raw: Variant) -> String:
    var appearance:=normalize(raw)
    if appearance.is_empty(): return ""
    return canonical({"schema":SCHEMA,"rig":RIG,"appearance":appearance}).sha256_text()

static func identity_from_nonce(nonce: String) -> String:
    if not is_hex(nonce,64): return ""
    return ("bz-character-v1:"+nonce).sha256_text()

static func region_id(character_id: String, region: String) -> String:
    if not is_hex(character_id,64) or not REGIONS.has(region): return ""
    return ("bz-region-v1:"+character_id+":"+region).sha256_text()

static func new_nonce() -> String:
    return Crypto.new().generate_random_bytes(32).hex_encode()

static func create_record(nonce: String, label: String, raw: Variant) -> Dictionary:
    var appearance:=normalize(raw)
    var id:=identity_from_nonce(nonce)
    var clean_name:=label.strip_edges()
    if appearance.is_empty() or id.is_empty() or clean_name.is_empty() or clean_name.length()>48:
        return {}
    for c in clean_name:
        if c.unicode_at(0)<32 or c.unicode_at(0)==127: return {}
    var record: Dictionary = {
        "schema": SCHEMA, "rig": RIG, "nonce":nonce, "character_id":id,
        "name":clean_name, "appearance":appearance, "build_hash":appearance_hash(appearance)
    }
    record.revision_hash=canonical(record).sha256_text()
    return record

static func verify(raw: Variant) -> Dictionary:
    if typeof(raw)!=TYPE_DICTIONARY or raw.size()!=8 or not integer(raw.get("schema"),SCHEMA,SCHEMA):
        return {}
    if raw.get("rig")!=RIG or not is_hex(raw.get("nonce"),64) or typeof(raw.get("name"))!=TYPE_STRING:
        return {}
    var expected:=create_record(raw.nonce,raw.name,raw.get("appearance"))
    if expected.is_empty(): return {}
    for key in ["character_id","build_hash","revision_hash","name"]:
        if raw.get(key)!=expected[key]: return {}
    return expected

static func finished_skin(appearance: Dictionary) -> Color:
    # Pallor is applied relative to the base complexion, not a white overlay.
    # Deep tones remain deep, with increasingly desaturated/cool undertones.
    var base:=Color.html(appearance.skin)
    var luma:=base.r*.2126+base.g*.7152+base.b*.0722
    var ash:=clampf(luma+.08*(1.0-luma),0.0,1.0)
    var target:=Color(ash,ash,ash)
    match appearance.complexion:
        "cool": target=Color(ash*.95,ash*1.015,ash*1.055)
        "olive": target=Color(ash*.94,ash*1.05,ash*.87)
    return base.lerp(target,float(appearance.pallor)/100.0).clamp()

static func filename(record: Dictionary) -> String:
    return record.character_id+"_"+record.revision_hash+".json"

static func read(path: String) -> Dictionary:
    var file:=FileAccess.open(path,FileAccess.READ)
    if file==null or file.get_length()>16384: return {}
    var json:=JSON.new()
    if json.parse(file.get_as_text())!=OK: return {}
    var record:=verify(json.data)
    if record.is_empty() or path.get_file()!=filename(record): return {}
    return record

static func save(record: Dictionary, directory: String=DIRECTORY) -> Dictionary:
    var valid:=verify(record)
    if valid.is_empty(): return {"ok":false,"message":"Record validation failed"}
    var absolute:=ProjectSettings.globalize_path(directory)
    var err:=DirAccess.make_dir_recursive_absolute(absolute)
    if err!=OK: return {"ok":false,"message":"Cannot create character directory: "+error_string(err)}
    var path:=directory.path_join(filename(valid))
    if FileAccess.file_exists(path):
        var existing:=read(path)
        if existing==valid: return {"ok":true,"message":"Revision already saved","path":path}
        return {"ok":false,"message":"Existing revision failed integrity check; not overwritten"}
    var temp:=directory.path_join(".pending-"+new_nonce()+".tmp")
    var f:=FileAccess.open(temp,FileAccess.WRITE)
    if f==null: return {"ok":false,"message":"Cannot write record"}
    f.store_string(JSON.stringify(valid,"  ",true)+"\n")
    f.flush()
    err=f.get_error()
    f.close()
    if err==OK:
        # Verify actual disk contents before publishing the revision.
        var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(temp))
        if verify(parsed)!=valid: err=ERR_FILE_CORRUPT
    if err==OK:
        err=DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
    if err!=OK:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
        return {"ok":false,"message":"Save failed: "+error_string(err)}
    if read(path)!=valid: return {"ok":false,"message":"Saved file failed read-back validation"}
    return {"ok":true,"message":"Revision saved and verified","path":path}

static func list_records(directory: String=DIRECTORY) -> Dictionary:
    var list: Array[Dictionary]=[]
    var rejected:=0
    var dir:=DirAccess.open(directory)
    if dir==null: return {"records":list,"rejected":0}
    for entry in dir.get_files():
        if not entry.ends_with(".json"): continue
        var path:=directory.path_join(entry)
        var record:=read(path)
        if record.is_empty():
            rejected+=1
        else:
            list.append({"record":record,"path":path,"modified":FileAccess.get_modified_time(path)})
    list.sort_custom(func(a,b): return a.modified>b.modified if a.modified!=b.modified else a.path>b.path)
    return {"records":list,"rejected":rejected}
