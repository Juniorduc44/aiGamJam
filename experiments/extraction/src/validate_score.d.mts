import type {Score} from './scores.ts'
export function validate(entry:unknown,rules?:'5'|'legacy'): Promise<true>
export function integrityHash(payload:Omit<Score,'integrityHash'>):Promise<string>
export function compare(a:Score,b:Score):number

export function validName(name:unknown):name is string
