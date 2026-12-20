#!/usr/bin/env python3
"""Draws docs/images/map.svg, the repository architecture map.

usage: python3 scripts/diagrams/map.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/map.svg
Icons are the official vendor icons in icons/ (from the draw.io libraries and CNCF artwork); fonts are Geist (SIL OFL 1.1).
"""
import base64,html,pathlib,sys

HERE=pathlib.Path(__file__).resolve().parent
IC=str(HERE/'icons')+'/'; F=str(HERE/'fonts')+'/'
def icon(h): return 'data:image/svg+xml;base64,'+base64.b64encode(open(IC+h+'.svg','rb').read()).decode()
def font(n): return base64.b64encode(open(F+n,'rb').read()).decode()
INK='#111716'; MUTE='#5B6663'; RULE='#DDE3E0'; TEAL='#0B6B74'; PAPER='#F6F7F5'; PANEL='#EEF1EF'
o=[]
def e(s): return html.escape(s,quote=True)
def text(x,y,s,size=14,w=400,fill=INK,anchor='start',mono=False,ls=None):
    fam="'Geist Mono',ui-monospace,monospace" if mono else "Geist,system-ui,-apple-system,'Segoe UI',sans-serif"
    extra=f' letter-spacing="{ls}"' if ls else ''
    o.append(f'<text x="{x}" y="{y}" font-family="{fam}" font-size="{size}" font-weight="{w}" fill="{fill}" text-anchor="{anchor}"{extra}>{e(s)}</text>')
def rect(x,y,w,h,fill='#fff',stroke=RULE,r=8,dash=None,sw=1):
    d=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')
def img(h,x,y,s=28): o.append(f'<image x="{x}" y="{y}" width="{s}" height="{s}" href="{icon(h)}" preserveAspectRatio="xMidYMid meet"/>')
# neutral outline icons (24 grid), teal stroke
P={
'compass':'<circle cx="12" cy="12" r="10"/><path d="m16.2 7.8-2.1 6.3-6.3 2.1 2.1-6.3z"/>',
'spec':'<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><path d="M8 13h8M8 17h5"/>',
'decision':'<circle cx="6" cy="6" r="2.5"/><circle cx="18" cy="6" r="2.5"/><circle cx="12" cy="19" r="2.5"/><path d="M6 8.5v1.5a3 3 0 0 0 3 3h6a3 3 0 0 0 3-3V8.5M12 13v3.5"/>',
'ruler':'<path d="M3 7.5 7.5 3l13.5 13.5-4.5 4.5z"/><path d="m7 9 1.5-1.5M10 12l1.5-1.5M13 15l1.5-1.5"/>',
'book':'<path d="M2 4h6a4 4 0 0 1 4 4v13a3 3 0 0 0-3-3H2zM22 4h-6a4 4 0 0 0-4 4v13a3 3 0 0 1 3-3h7z"/>',
'map':'<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2z"/><path d="M9 4v14M15 6v14"/>',
'shield':'<path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4"/>',
'gate':'<circle cx="12" cy="12" r="9"/><path d="m8 12 3 3 5-6"/>',
'scale':'<path d="M12 3v18M7 21h10M4 7h16"/><path d="m4 7-3 6a3 3 0 0 0 6 0zM20 7l-3 6a3 3 0 0 0 6 0z"/>',
'clock':'<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h4"/><path d="M14 2v6h6v2"/><circle cx="17" cy="17" r="5"/><path d="M17 15v2l1.5 1.5"/>',
'plug':'<path d="M9 2v6M15 2v6M6 8h12v4a6 6 0 0 1-12 0zM12 18v4"/>',
'archive':'<rect x="2" y="3" width="20" height="5" rx="1"/><path d="M4 8v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8M10 12h4"/>',
'tag':'<path d="M12.6 2.6A2 2 0 0 0 11.2 2H4a2 2 0 0 0-2 2v7.2a2 2 0 0 0 .6 1.4l8.7 8.7a2.4 2.4 0 0 0 3.4 0l6.6-6.6a2.4 2.4 0 0 0 0-3.4z"/><circle cx="7.5" cy="7.5" r="1.5"/>',
'flask':'<path d="M9 2h6M10 2v7L4.5 19a2 2 0 0 0 1.8 3h11.4a2 2 0 0 0 1.8-3L14 9V2"/><path d="M7 15h10"/>',
'term':'<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m6 9 3 3-3 3M12 15h5"/>',
'bot':'<rect x="4" y="8" width="16" height="12" rx="2"/><path d="M12 8V4M9 4h6M2 14h2M20 14h2"/><circle cx="9" cy="14" r="1"/><circle cx="15" cy="14" r="1"/>',
'folder':'<path d="M3 6a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
'opa':'<path d="M12 3 3 8v8l9 5 9-5V8z"/><path d="M12 8v8M8.5 10l3.5 2 3.5-2"/>',
'key':'<circle cx="7.5" cy="15.5" r="4.5"/><path d="m10.7 12.3 9.8-9.8M17 6l3 3M14 9l2 2"/>',
'pulse':'<path d="M3 12h4l3-8 4 16 3-8h4"/>',
'refresh':'<path d="M21 12a9 9 0 1 1-3-6.7L21 8"/><path d="M21 3v5h-5"/>',
'globe':'<circle cx="12" cy="12" r="10"/><path d="M2 12h20M12 2a15 15 0 0 1 0 20M12 2a15 15 0 0 0 0 20"/>',
'layers':'<path d="m12 2 10 5-10 5L2 7z"/><path d="m2 12 10 5 10-5M2 17l10 5 10-5"/>',
'check':'<path d="M9 11l3 3 8-8"/><path d="M20 12v6a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h9"/>',
}
def nic(k,x,y,s=26,c=TEAL):
    sc=s/24
    o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="none" stroke="{c}" stroke-width="{1.6/sc*1.0 if sc<1 else 1.6}" stroke-linecap="round" stroke-linejoin="round">{P[k]}</g>')
def arrow(x1,y1,x2,y2,c=TEAL):
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{c}" stroke-width="1.6" marker-end="url(#ah)"/>')
def num(x,y,n,label,sub=None):
    text(x,y,n,13,400,TEAL,mono=True); text(x+28,y,label,19,600)
    if sub: text(x+28+len(label)*10.2+16,y,sub,14,400,MUTE)


def wrap(W,H,title,desc):
    fonts=''.join(f"@font-face{{font-family:'{fam}';font-weight:{wt};src:url(data:font/woff2;base64,{font(fn)}) format('woff2');}}" for fam,wt,fn in [('Geist',400,'Geist-Regular.woff2'),('Geist',600,'Geist-SemiBold.woff2'),('Geist Mono',400,'GeistMono-Regular.woff2')])
    return f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img">
<title>{e(title)}</title>
<desc>{e(desc)}</desc>
<defs><style>{fonts}</style><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="12" markerHeight="12" markerUnits="userSpaceOnUse" orient="auto"><path d="M0 0L10 5L0 10z" fill="{TEAL}"/></marker></defs>
<rect width="{W}" height="{H}" fill="{PAPER}"/>
{''.join(o)}
</svg>'''
def path(d,c=TEAL,dash=None):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="1.6" stroke-linejoin="round"{ds} marker-end="url(#ah)"/>')
def chip(x,y,s,w=None,fill='#fff',stroke=RULE,col=INK,mono=True,size=12.5):
    w=w or (len(s)*7.6+18)
    rect(x,y,w,24,fill,stroke,12); text(x+w/2,y+16.5,s,size,400,col,'middle',mono=mono); return w

# ---- the diagram ----
BOR='#BFCAC6'; SUB='#3F4A47'; TINT='#EEF5F5'; TBOR='#B9D6D8'; LANE='#ECF0EE'
W=1800; M=40; SW=2.4
def line(x1,y1,x2,y2,dash=None,head=True,sw=SW,c=TEAL):
    ds=f' stroke-dasharray="{dash}"' if dash else ''; cap='round' if dash else 'butt'
    mk=' marker-end="url(#ah)"' if head else ''
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{c}" stroke-width="{sw}" stroke-linecap="{cap}"{ds}{mk}/>')
def rp(pts,rad=10):
    d=f'M{pts[0][0]} {pts[0][1]}'
    for i in range(1,len(pts)-1):
        (x0,y0),(x1,y1),(x2,y2)=pts[i-1],pts[i],pts[i+1]
        def toward(a,b,k):
            dx=b[0]-a[0]; dy=b[1]-a[1]; L=max(abs(dx),abs(dy)) or 1; k=min(k,L/2); return (a[0]+dx/L*k,a[1]+dy/L*k)
        p1=toward((x1,y1),(x0,y0),rad); p2=toward((x1,y1),(x2,y2),rad)
        d+=f' L{p1[0]} {p1[1]} Q{x1} {y1} {p2[0]} {p2[1]}'
    return d+f' L{pts[-1][0]} {pts[-1][1]}'
def pth(d,dash=None,head=True,sw=SW,c=TEAL):
    ds=f' stroke-dasharray="{dash}"' if dash else ''; cap='round' if dash else 'butt'
    mk=' marker-end="url(#ah)"' if head else ''
    o.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="{cap}"{ds}{mk}/>')
def circ(x,y,n,r=16):
    o.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{TEAL}"/>'); text(x,y+6,n,16,700,'#fff','middle')
def shield(x,y,s=18,c=TEAL,fill=TINT):
    sc=s/24; o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="{fill}" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4" fill="none"/></g>')
def gate(x,y,w,label):
    rect(x,y,w,32,TINT,TEAL,16,None,1.6); shield(x+9,y+6,20); text(x+36,y+21,label,14,600,TEAL)
def tag(x,y,s,anchor='middle',mono=True,size=14,fill='#fff'):
    w=len(s)*(8.6 if mono else 7.9)+20; x0=x-w/2 if anchor=='middle' else (x-w if anchor=='end_' else x)
    rect(x0,y,w,26,fill,TBOR,13); text(x0+w/2,y+18,s,size,600,TEAL,'middle',mono=mono); return w
def head(x,y,n,label,sub,size=24):
    circ(x+16,y-7,n); text(x+42,y,label,size,700)
    text(x+42+len(label)*size*0.56+18,y,sub,16,500,SUB)
GEO=[]

# header
text(M,70,'Multi-cloud landing zones: repository architecture',38,700)
text(M,104,'Repository structure, platform foundations and engineering controls across AWS, Azure and Google Cloud.',18,500,SUB)

lx=W-M-560; ly=78
lx-=60; line(lx,ly-5,lx+46,ly-5,dash='1 5',sw=3); o[-1]=o[-1].replace('stroke-linecap="butt"','stroke-linecap="round"'); shield(lx+56,ly-17,22); text(lx+84,ly,'Policy check',14,600,TEAL); lx+=60
line(lx+150,ly-5,lx+196,ly-5); text(lx+208,ly,'Uses or calls',14,500,SUB)
o.append(f'<circle cx="{lx+352}" cy="{ly-5}" r="5" fill="{TEAL}"/>'); line(lx+352,ly-5,lx+398,ly-5); text(lx+410,ly,'Platform outputs',14,500,SUB)
# 01 Architecture & design (medium)
y=136
rect(M,y,W-2*M,138,LANE,LANE,10)
head(M+20,y+40,'1','Architecture and design','docs/   the intent every folder below implements')
items=[('compass','intent.md','Architecture vision'),('spec','spec/','Cloud and delivery specs'),
('decision','decisions/','Why each choice, per cloud'),('ruler','standards/','Naming, tagging, controls'),
('book','runbooks/','Deploy, DR, AI kill switch'),('map','guides/','Walkthrough, production')]
cw=(W-2*M-40-5*14)/6
for i,(k,a,b) in enumerate(items):
    x=M+20+i*(cw+14); rect(x,y+58,cw,64,'#fff',BOR,8,None,1.3)
    nic(k,x+14,y+78,26); text(x+52,y+84,a,17,600,mono=True); text(x+52,y+107,b,16,500,SUB)

# 02 Tenant vending (high)
y2=y=298; h2=414
rect(M,y,W-2*M,h2,LANE,TEAL,10,None,1.3)
head(M+20,y+40,'2','Tenant vending','the folders behind every vended tenant, and what each one uses')
gap=60; cw=(W-2*M-40-4*gap)/5; ch=280; cy=y+60
def cx_(i): return M+20+i*(cw+gap)
def vcard(i,ics,title,path,hl=False):
    x=cx_(i); rect(x,cy,cw,ch,'#fff',TEAL if hl else BOR,8,None,2.2 if hl else 1.3)
    ix=x+16
    for h in ics: img(h,ix,cy+16,32); ix+=38
    text(ix+4,cy+40,title,18,700)
    text(x+16,cy+74,path,16,600,TEAL,mono=True)
    o.append(f'<line x1="{x+16}" y1="{cy+90}" x2="{x+cw-16}" y2="{cy+90}" stroke="{RULE}"/>')
    return x
def body(x,lines,first=2):
    for j,l in enumerate(lines): text(x+16,cy+118+j*25,l,16,500,INK if j<first else SUB)
x=vcard(0,['servicenow','github'],'Team requests','requests/')
body(x,['From a ServiceNow form','or a GitHub pull request','teams/, migrations/','schemas/, placement/'])
x=vcard(1,['python','opa'],'Vending script','scripts/vend.py')
body(x,['Validates each request','against the schema','Evaluates OPA','placement policy','Generates tenant folders'],2)
x=vcard(2,['aws','azure','google-cloud'],'Tenants','tenants/',hl=True)
text(x+16,cy+118,'One folder per app, cloud,',16,500); text(x+16,cy+143,'environment and region',16,500)
for j,(nm,c) in enumerate([('amla/','AWS'),('frda/','Azure'),('doca/','Google Cloud')]):
    yy=cy+170+j*25; text(x+16,yy,nm,16,600,mono=True); text(x+80,yy,c,16,500,SUB)
gate(x+12,cy+ch-46,cw-24,'Reviewed pull request')
x=vcard(3,['terraform'],'Blueprints','blueprints/ai-agent/')
body(x,['AWS: account, workload','Azure: subscription','GCP: project, workload','Reusable Terraform blueprints','across three clouds'])
x=vcard(4,['terraform'],'Modules','modules/')
body(x,['Terraform building blocks','aws/ azure/ gcp/ shared/','Each with its own tests'],1)
my=cy+ch/2
for i,lab in enumerate(['input','writes','calls','calls']):
    line(cx_(i)+cw+4,my,cx_(i+1)-6,my)
    tag(cx_(i)+cw+gap/2,my-38,lab)
# policy bracket under tenant cards
by=cy+ch+30
TB=[cx_(2)+46,cx_(3)+cw/2,cx_(4)+cw/2]

# 03 Multi-cloud platform foundation (highest)
y3=y=y2+h2+56; ph=688
rect(M,y,W-2*M,ph,'#fff',TEAL,10,None,2.4)
head(M+20,y+40,'3','Multi-cloud platform foundation','platform/   common foundation, cloud-native implementation')
xx=W-M-20
for h,pt in reversed([('aws','platform/aws/'),('azure','platform/azure/'),('google-cloud','platform/gcp/')]):
    w_=len(pt)*8.6; text(xx,y+46,pt,14,600,TEAL,'end',mono=True); img(h,xx-w_-36,y+24,28); xx-=w_+60
px=M+20; pw=350; py=y+62; pH=ph-82
# policies panel
rect(px,py,pw,pH,TINT,TEAL,8,None,1.6)
shield(px+16,py+16,30); text(px+56,py+40,'policies/',18,700,TEAL,mono=True)
text(px+16,py+70,'Common control objectives,',16,600,INK); text(px+16,py+90,'cloud-native enforcement',16,600,INK)
text(px+16,py+112,'Applies to platform and tenants',14,500,SUB)
o.append(f'<line x1="{px+16}" y1="{py+128}" x2="{px+pw-16}" y2="{py+128}" stroke="{TBOR}"/>')
pol=[('shield','guardrails/','14 guardrails, GR-01 to GR-14'),('opa','opa/','Guardrail checks on applicable plans'),
('check','checkov/','Custom IaC rules'),('scale','controls/','APRA, ISM, Essential Eight'),
('clock','exceptions/','Owner and expiry, in Git'),('plug','tooling/','Read-only hooks for bank tools'),
('archive','backup/','Backup tiers'),('tag','tagging/','Six required tags')]
for j,(k,a,b) in enumerate(pol):
    yy=py+146+j*56; nic(k,px+16,yy,24); text(px+52,yy+11,a,16,600,mono=True); text(px+52,yy+32,b,16,500,SUB)
ty=py+146+5*56
# target foundation: one stack, the same in every cloud, each band tagged with the folders that build it
mx=px+pw+40; mw=W-M-20-mx
def ltag(x,y,t):
    w_=len(t)*8.6+20; rect(x,y,w_,26,TEAL,TEAL,13); text(x+w_/2,y+18,t,14,600,'#fff','middle',mono=True); return w_
def band(yy,h,icon,name,desc,tags,fill='#fff',stroke=BOR,sw=1.3,img_=None,w=None,x=None,dx=340):
    mx_,mw_=(x if x is not None else mx),(w or mw)
    rect(mx_,yy,mw_,h,fill,stroke,8,None,sw)
    if img_: img(img_,mx_+16,yy+h/2-13,26)
    else: nic(icon,mx_+17,yy+h/2-12,24)
    text(mx_+56,yy+h/2+6,name,18,700); text(mx_+dx,yy+h/2+6,desc,16,500,SUB)
    tx_=mx_+mw_-14
    for t in reversed(tags):
        w_=len(t)*8.6+20; ltag(tx_-w_,yy+h/2-13,t) if t[:2].isdigit() else tag(tx_-w_,yy+h/2-13,t,anchor='start'); tx_-=w_+8
top=py
ww=mw*0.6
band(top,60,'layers','Workload landing zones','New tenants, vended per region (section 2)',['tenants/'],TINT,TEAL,2,w=ww,dx=300)
band(top,60,'plug','Brownfield onboarding','',['60-transitional/'],'#fff',BOR,1.3,w=mw-ww-12,x=mx+ww+12,dx=250)
text(mx,top+82,'Numbered platform layers deploy in sequence; tenants consume platform outputs without modifying the platform.',14,600,TEAL)
areas=[
('term',None,'Platform automation','IaC, pipelines, vending and policy as code',['00-bootstrap/']),
('folder',None,'Organisation','Hierarchy, environments, preventive guardrails',['10-org/','40-security/']),
(None,'entra-id','Identity and access','Entra ID federation, PIM, workload identity, emergency access',['20-identity/','shared/entra/']),
('pulse',None,'Security operations','Central logs, SIEM, posture, detection as code',['30-logging/','40-security/']),
('decision',None,'Connectivity','Hub per region, inspection, hybrid and cross-cloud links, DNS',['50-network/']),
('key',None,'Data protection','Customer-managed keys, HSM, post-quantum readiness',['30-logging/','40-security/']),
('refresh',None,'Resilience','Primary and recovery regions, backup tiers',['policies/backup/']),
('tag',None,'Cost and governance','Tags, budgets, control mapping, exceptions',['policies/']),
]
y0=top+96; bh=50; g=5
for i,(ic,im,n,d,t) in enumerate(areas): band(y0+i*(bh+g),bh,ic,n,d,t,img_=im)
yr=y0+len(areas)*(bh+g)+11
rect(mx,yr,mw,54,'#F6F8F7',RULE,8)
nic('globe',mx+17,yr+15,24); text(mx+56,yr+33,'Regions',18,700)
for k,(r_,sub) in enumerate([('Sydney','primary'),('Melbourne','recovery'),('Singapore','no Australian customer data')]):
    xx=mx+340+k*270; text(xx,yr+33,r_,16,600); text(xx+(len(r_)*9+8),yr+33,sub,16,500,SUB)
# policies apply to every band
line(px+pw+4,y0+4*(bh+g)-g/2,mx-6,y0+4*(bh+g)-g/2,dash='1 5',sw=3)
# platform -> tenants connector (gap between 02 and 03)
tx=cx_(2)+cw-54
# policies -> platform and tenants: from policies panel up into the vending row
pxm=px+70
pth(rp([(pxm,y3),(pxm,by),(TB[2],by)]),head=False,dash='1 5',sw=3)
for xx in TB: line(xx,by,xx,cy+ch+6,dash='1 5',sw=3)
shield(pxm+14,by+6,20); text(pxm+40,by+22,'Policy checks on applicable tenant plans',14,600,TEAL)
# bridge where the platform arrow crosses the policy line
line(tx,by-9,tx,by+9,head=False,sw=12,c=LANE)
line(tx,y3-2,tx,cy+ch+6)
tag(tx+12,y3-41,'platform outputs',anchor='start')
rect(tx-8,y3-4,16,8,'#fff','none',0)
o.append(f'<circle cx="{tx}" cy="{y3}" r="5" fill="{TEAL}"/>')
o.append(f'<circle cx="{pxm}" cy="{y3}" r="5" fill="{TEAL}"/>')

# 04 Engineering assurance & delivery (medium)
y4=y=y3+ph+24; h4=262
rect(M,y,W-2*M,h4,LANE,LANE,10)
head(M+20,y+40,'4','Engineering assurance and delivery','validation, policy checks, planning and controlled deployment')
rect(M+20,y+58,W-2*M-40,34,TINT,TBOR,17)
shield(M+32,y+64,22); text(M+62,y+80,'Applies across the whole repository: every pull request to platform/, tenants/, blueprints/, modules/ and policies/',14,600,TEAL)
bc=[
 ('tests/',[('n','flask')],['Mocked providers','Secure and insecure fixtures','Tests for the scripts']),
 ('scripts/',[('n','term')],['check.sh: fmt, validate, test','policy-test.sh: OPA, Checkov','tflint, pipeline, GitHub setup']),
 ('.github/workflows/',[('i','github-actions')],['GitHub Actions, layer order','Policy, security and cost checks','Keyless cloud authentication via OIDC']),
 ('templates/team-repo/',[('i','github')],['Starter repo per vended team','Keyless deploy workflow','Evals for agent workloads']),
 ('agents/ + AGENTS.md',[('n','bot')],['Rules for AI coding agents','Skills: vend, guardrail, build','A review prompt']),
]
g=14; cw4=(W-2*M-40-4*g)/5; cy4=y+106
for i,(t,ics,lines) in enumerate(bc):
    x=M+20+i*(cw4+g); rect(x,cy4,cw4,136,'#fff',BOR,8,None,1.3)
    text(x+16,cy4+30,t,17,600,mono=True)
    for kind,h in ics:
        if kind=='i': img(h,x+cw4-44,cy4+10,28)
        else: nic(h,x+cw4-44,cy4+11,26)
    for j,l in enumerate(lines): text(x+16,cy4+62+j*25,l,16,500,INK if j==0 else SUB)
H=y4+h4+46
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: repository architecture','Repository architecture. 1 Architecture and design: docs. 2 Tenant vending: requests, read by scripts/vend.py, which writes tenants, which call blueprints, which call modules. 3 Multi-cloud platform foundation: policies applying to platform and tenants, eight foundation areas, the same in AWS, Azure and Google Cloud, each tagged with its folders; tenants consume platform outputs. 4 Engineering assurance and delivery: tests, scripts, workflows, team repo template and agent rules, applied across the repository.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/map.svg')
open(out,'w').write(svg)
