"""Safety check of the text files. Usage: python3 -I installer/safety.py <folder with the .sql file and nl_NL> [game schema file]"""
import sys,os,re,sqlite3,unicodedata,collections
T=sys.argv[1];bad=[]
def no(*a): bad.append(' '.join(map(str,a)))
# 1. SQL: only plain INSERTs of nl_NL rows into the language tables
raw=open(T+'/LocalizationDatabase_Data.sql',encoding='utf-8-sig').read()
ok={'Languages','DefaultAudioLanguages','SteamLanguages','LanguagePriorities','FontStyleSheets'}
for l in filter(str.strip,raw.splitlines()):
    m=re.fullmatch(r'''INSERT INTO "(\w+)" VALUES\((?:\s*(?:'[^']*'|null|NULL|\d+)\s*,?)+\);''',l.strip())
    if not m or m.group(1) not in ok or 'nl_NL' not in l: no('SQL line:',l)
if len(sys.argv)>2:
    d=sqlite3.connect(':memory:');d.executescript(open(sys.argv[2],encoding='utf-8-sig').read())
    acts=collections.Counter()
    def auth(a,x,y,*z):
        if a not in(sqlite3.SQLITE_INSERT,sqlite3.SQLITE_TRANSACTION,sqlite3.SQLITE_READ,sqlite3.SQLITE_SELECT): no('SQL action',a,x,y); return sqlite3.SQLITE_DENY
        if a==sqlite3.SQLITE_INSERT: acts[x]+=1
        return sqlite3.SQLITE_OK
    d.set_authorizer(auth);d.executescript(raw);print('SQL ran on the game schema; inserts per table:',dict(acts))
# 2. XML: plain text rows for nl_NL only
n=0;urls=set();files=0
import xml.etree.ElementTree as ET
for root,ds,fs in os.walk(T+'/nl_NL'):
    if ds: no('subfolders',ds)
    for f in fs:
        p=os.path.join(root,f);files+=1
        if os.path.islink(p) or not f.endswith('.xml'): no('file type',f);continue
        b=open(p,'rb').read();s=b.decode('utf-8-sig')
        if re.search(r'<!DOCTYPE|<!ENTITY|<\?(?!xml )|<!\[CDATA|xi:include',s,re.I): no('XML feature in',f)
        for ch in set(s):
            if unicodedata.category(ch) in('Cc','Cf','Co','Cn') and ch not in '\n\r\t\ufeff\u00ad\u200b': no('hidden character U+%04X in %s'%(ord(ch),f))
        r=ET.fromstring(b)
        if r.tag!='GameData': no('root',r.tag,f)
        for lt in r:
            if lt.tag!='LocalizedText' or lt.attrib: no('table',lt.tag,f)
            for e in lt:
                n+=1
                if e.tag not in('Replace','Row') or set(e.attrib)!={'Language','Tag'} or e.get('Language')!='nl_NL' or not re.fullmatch(r'[A-Za-z0-9_]+',e.get('Tag','')): no('row',f,e.tag,e.attrib)
                for c in e:
                    if c.tag not in('Text','Gender','Plurality') or len(c) or c.attrib: no('field',f,e.get('Tag'),c.tag)
                    urls|=set(re.findall(r'(?:https?://|www\.)[^\s<\[]+',c.text or ''))
print('files',files,'entries',n,'web addresses in text',sorted(urls))
print('PROBLEMS' if bad else 'OK: no problems',len(bad));[print(' ',x) for x in bad[:40]]
sys.exit(bool(bad))
