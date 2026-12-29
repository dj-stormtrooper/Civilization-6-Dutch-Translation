"""Makes the zip for players. Usage: python3 installer/build.py <version label> <out.zip>"""
import sys,os,hashlib,zipfile,re
V,O=sys.argv[1:3]
I=os.path.dirname(os.path.abspath(__file__));T=os.path.dirname(I);C=T+'/CHANGES.txt';L=T+'/LICENSE'
crlf=lambda s:re.sub(r'\r*\n','\r\n',s).encode('utf-8')
rd=lambda p:open(p,encoding='utf-8',newline='').read()
name='civ6-dutch/';files={}
sha=[]
for rel in ['LocalizationDatabase_Data.sql']+['nl_NL/'+f for f in sorted(os.listdir(T+'/nl_NL'))]:
    assert re.fullmatch(r'LocalizationDatabase_Data\.sql|nl_NL/[A-Za-z0-9_]+\.xml',rel),rel
    b=open(os.path.join(T,rel),'rb').read();files['Text/'+rel]=b;sha.append(hashlib.sha256(b).hexdigest()+'  '+rel)
files['tools/files.sha256']=crlf('\n'.join(sha)+'\n')
for f in('Install.bat','Uninstall.bat','tools/setup.ps1','tools/earlier-version.sha256'):
    s=rd(os.path.join(I,f));s.encode('ascii');files[f]=crlf(s)
files['README.txt']=crlf(rd(I+'/README.txt').replace('@VERSION@',V))
files['CHANGES.txt']=crlf(rd(C));files['LICENSE.txt']=crlf(rd(L))
with zipfile.ZipFile(O,'w',zipfile.ZIP_DEFLATED) as z:
    for k in sorted(files): z.writestr(zipfile.ZipInfo(name+k,(2026,12,29,12,0,0)),files[k],zipfile.ZIP_DEFLATED)
print(O,len(files),'files',hashlib.sha256(open(O,'rb').read()).hexdigest())
