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
<defs><style>{fonts}</style><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="17" markerHeight="17" markerUnits="userSpaceOnUse" orient="auto"><path d="M0 0L10 5L0 10z" fill="{TEAL}"/></marker></defs>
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
W=1800; M=40; SW=2.6
def line(x1,y1,x2,y2,dash=None,head=True,sw=SW,c=TEAL):
    ds=f' stroke-dasharray="{dash}"' if dash else ''; cap='round' if dash else 'butt'
    mk=' marker-end="url(#ah)"' if head else ''
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{c}" stroke-width="{sw}" stroke-linecap="{cap}"{ds}{mk}/>')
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
def tag(x,y,s,anchor='middle',mono=True,size=12.5,fill='#fff'):
    w=len(s)*(7.7 if mono else 7.2)+18; x0=x-w/2 if anchor=='middle' else x
    rect(x0,y,w,24,fill,TBOR,12); text(x0+w/2,y+16.5,s,size,600,TEAL,'middle',mono=mono); return w
def head(x,y,n,label,sub,size=23):
    circ(x+16,y-7,n); text(x+42,y,label,size,700)
    text(x+42+len(label)*size*0.56+18,y,sub,16,500,SUB)
GEO=[]

# header
text(M,70,'Multi-cloud landing zones: repository architecture',38,700)
text(M,104,'Repository structure, platform foundations and engineering controls across AWS, Azure and Google Cloud.',17,500,SUB)

lx=W-M-560; ly=78
lx-=60; line(lx,ly-5,lx+46,ly-5,dash='1.5 6',sw=3.2); o[-1]=o[-1].replace('stroke-linecap="butt"','stroke-linecap="round"'); shield(lx+56,ly-17,22); text(lx+84,ly,'Policy check',15,600,TEAL); lx+=60
line(lx+150,ly-5,lx+196,ly-5); text(lx+208,ly,'Uses or calls',15,500,SUB)
o.append(f'<circle cx="{lx+352}" cy="{ly-5}" r="5" fill="{TEAL}"/>'); line(lx+352,ly-5,lx+398,ly-5); text(lx+410,ly,'Platform outputs',15,500,SUB)
# 01 Architecture & design (medium)
y=136
rect(M,y,W-2*M,138,LANE,LANE,10)
head(M+20,y+40,'1','Architecture & design','docs/   the intent every folder below implements')
items=[('compass','intent.md','Architecture vision'),('spec','spec/','Cloud and delivery specs'),
('decision','decisions/','Why each choice, per cloud'),('ruler','standards/','Naming, tagging, controls'),
('book','runbooks/','Deploy, DR, AI kill switch'),('map','guides/','Walkthrough, production')]
cw=(W-2*M-40-5*14)/6
for i,(k,a,b) in enumerate(items):
    x=M+20+i*(cw+14); rect(x,y+58,cw,64,'#fff',BOR,8,None,1.3)
    nic(k,x+14,y+78,26); text(x+52,y+84,a,17,600,mono=True); text(x+52,y+106,b,16.5,500,SUB)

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
    text(ix+4,cy+40,title,19,700)
    text(x+16,cy+74,path,16,600,TEAL,mono=True)
    o.append(f'<line x1="{x+16}" y1="{cy+90}" x2="{x+cw-16}" y2="{cy+90}" stroke="{RULE}"/>')
    return x
def body(x,lines,first=2):
    for j,l in enumerate(lines): text(x+16,cy+118+j*25,l,16.5,500,INK if j<first else SUB)
x=vcard(0,['servicenow','github'],'Team requests','requests/')
body(x,['From a ServiceNow form','or a GitHub pull request','teams/, migrations/','schemas/, placement/'])
x=vcard(1,['python','opa'],'Vending script','scripts/vend.py')
body(x,['Validates each request','against the schema','Evaluates OPA','placement policy','Generates tenant folders'],2)
x=vcard(2,['aws','azure','google-cloud'],'Tenants','tenants/',hl=True)
text(x+16,cy+118,'One folder per app, cloud,',16.5,500); text(x+16,cy+143,'environment and region',16.5,500)
for j,(nm,c) in enumerate([('amla/','AWS'),('frda/','Azure'),('doca/','Google Cloud')]):
    yy=cy+170+j*25; text(x+16,yy,nm,16.5,600,mono=True); text(x+80,yy,c,16.5,500,SUB)
gate(x+12,cy+ch-46,cw-24,'Reviewed pull request')
x=vcard(3,['terraform'],'Blueprints','blueprints/ai-agent/')
body(x,['AWS: account, workload','Azure: subscription','GCP: project, workload','One pattern, three clouds'])
x=vcard(4,['terraform'],'Modules','modules/')
body(x,['Building blocks per cloud','aws/ azure/ gcp/ shared/','Each with its own tests'],1)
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
head(M+20,y+40,'3','Multi-cloud platform foundation','platform/   seven layers per cloud, applied in number order, each its own state',25)
px=M+20; pw=350; py=y+62; pH=ph-82
# policies panel
rect(px,py,pw,pH,TINT,TEAL,8,None,1.6)
shield(px+16,py+16,30); text(px+56,py+40,'policies/',19,700,TEAL,mono=True)
text(px+16,py+70,'Common control objectives,',16.5,600,INK); text(px+16,py+90,'cloud-native enforcement',16.5,600,INK)
text(px+16,py+112,'Applies to platform and tenants',14,500,SUB)
o.append(f'<line x1="{px+16}" y1="{py+128}" x2="{px+pw-16}" y2="{py+128}" stroke="{TBOR}"/>')
pol=[('shield','guardrails/','14 guardrails, GR-01 to GR-14'),('opa','opa/','Guardrail checks on every plan'),
('check','checkov/','Custom IaC rules'),('scale','controls/','APRA, ISM, Essential Eight'),
('clock','exceptions/','Owner and expiry, in Git'),('plug','tooling/','Read-only hooks for bank tools'),
('archive','backup/','Backup tiers'),('tag','tagging/','Six required tags')]
for j,(k,a,b) in enumerate(pol):
    yy=py+146+j*56; nic(k,px+16,yy,24); text(px+52,yy+11,a,16,600,mono=True); text(px+52,yy+32,b,16.5,500,SUB)
ty=py+146+5*56
for k,h in enumerate(['azure-sentinel','datadog','venafi','jfrog']): img(h,px+pw-14-(4-k)*26,ty-6,22)
# matrix
mx=px+pw+40; mw=W-M-20-mx; lw=218; colw=(mw-lw)/3; rowh=54; top=py+66
bx=mx-14; line(bx,top+8,bx,top+7*rowh-8,head=False,dash='1.5 6',sw=3.2)
for r in range(7): line(bx,top+r*rowh+rowh/2,mx-4,top+r*rowh+rowh/2,dash='1.5 6',sw=3.2)
line(px+pw+4,top+3.5*rowh,bx,top+3.5*rowh,head=False,dash='1.5 6',sw=3.2)
text(bx-6,top-14,'all layers',13,600,TEAL)
clouds=[('aws','AWS','Control Tower, SRA','#FFF6E8','#EDC27E'),('azure','Azure','Azure Landing Zones','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','Enterprise foundations','#EEF7F0','#A9D6B6')]
chh=66+7*rowh+8
for c,(h,n,s,f,st) in enumerate(clouds):
    cx=mx+lw+c*colw
    rect(cx+5,py,colw-10,chh,f,st,8,None,1.4)
    img(h,cx+20,py+16,34); text(cx+64,py+40,n,18,700); text(cx+colw-20,py+40,s,13.5,500,SUB,'end')
rows=[
('00-bootstrap','State and pipeline trust',[('aws-s3','State bucket, OIDC roles'),('azure-storage','State storage, OIDC identities'),('gcp-seed-project','Seed project, state, WIF')]),
('10-org','Hierarchy',[('aws-organizations','Organizations, OUs'),('azure-management-groups','Management groups'),('gcp-project','Folders by environment')]),
('20-identity','Access through Entra ID',[('aws-iam-identity-center','Identity Center, break-glass'),('azure-pim','PIM, Conditional Access'),('gcp-project','Entra sign-in, PAM')]),
('30-logging','Central, locked logs',[('aws-security-lake','Log archive, Security Lake'),('azure-sentinel','Log Analytics, Sentinel'),('gcp-logging','Org log sinks, locked bucket')]),
('40-security','Guardrails and detection',[('aws-organizational-unit','SCPs, RCPs, GuardDuty'),('azure-security','ALZ policy, Defender, HSM'),('gcp-security','Org Policy, IAM deny, SCC')]),
('50-network','Hub, inspection, hybrid',[('aws-cloud-wan','Cloud WAN, Network Firewall'),('azure-virtual-wan','Virtual WAN, Firewall'),('gcp-vpc','Shared VPC, Cloud NGFW')]),
('60-transitional','Brownfield intake',[('aws-account','Existing accounts, audit mode'),('azure-subscription','Existing subscriptions'),('gcp-project','Existing projects, dry run')]),
]
perreg={('30-logging',0),('50-network',0),('50-network',1),('50-network',2)}
for r,(ln,ls,cells) in enumerate(rows):
    ry=top+r*rowh
    if r>0:
        o.append(f'<line x1="{mx}" y1="{ry}" x2="{mx+lw-8}" y2="{ry}" stroke="{RULE}"/>')
        for c in range(3):
            cx=mx+lw+c*colw; o.append(f'<line x1="{cx+18}" y1="{ry}" x2="{cx+colw-18}" y2="{ry}" stroke="#00000014"/>')
    text(mx+4,ry+23,ln,16,600,TEAL,mono=True); text(mx+4,ry+44,ls,16.5,500,SUB)
    for c,(h,t) in enumerate(cells):
        cx=mx+lw+c*colw
        img(h,cx+20,ry+11,32); text(cx+62,ry+(27 if (ln,c) in perreg else 33),t,16.5,500)
        if (ln,c) in perreg: text(cx+62,ry+45,'per region',12,400,SUB,mono=True)
# shared entra: one identity foundation for all three clouds
ey=py+chh+34; eh=72
for c in range(3):
    cx=mx+lw+c*colw+colw/2; line(cx,ey-4,cx,py+chh+6)
rect(mx+lw+5,ey,3*colw-10,eh,TINT,TEAL,8,None,2.2)
img('entra-id',mx+lw+22,ey+18,36)
text(mx+lw+72,ey+30,'Shared identity foundation',17,700); text(mx+lw+72+246,ey+30,'platform/shared/entra',16,600,TEAL,mono=True)
text(mx+lw+72,ey+54,'Serves all three clouds: five platform groups in Entra ID with PIM, and a keyless pipeline identity for group management.',16.5,500,INK)
text(mx+4,ey+30,'Identity for',16.5,600,SUB); text(mx+4,ey+52,'every cloud',16.5,600,SUB)
text(mx+4,ey+eh+34,'Regions: Sydney, Melbourne, Singapore. Tenants read platform outputs and never change them.',16.5,500,SUB)

# platform -> tenants connector (gap between 02 and 03)
tx=cx_(2)+cw-54
# policies -> platform and tenants: from policies panel up into the vending row
pxm=px+70
pth(f'M{pxm} {y3} L{pxm} {by} L{TB[2]} {by}',head=False,dash='1.5 6',sw=3.2)
for xx in TB: line(xx,by,xx,cy+ch+6,dash='1.5 6',sw=3.2)
shield(pxm+14,by+6,20); text(pxm+40,by+22,'policies/ checks every tenant plan too',14,600,TEAL)
# bridge where the platform arrow crosses the policy line
line(tx,by-9,tx,by+9,head=False,sw=12,c=LANE)
line(tx,y3-2,tx,cy+ch+6)
tag(tx+12,y3-40,'platform outputs',anchor='start',mono=False,size=13)
rect(tx-8,y3-4,16,8,'#fff','none',0)
o.append(f'<circle cx="{tx}" cy="{y3}" r="5" fill="{TEAL}"/>')
o.append(f'<circle cx="{pxm}" cy="{y3}" r="5" fill="{TEAL}"/>')

# 04 Engineering assurance & delivery (medium)
y4=y=y3+ph+24; h4=262
rect(M,y,W-2*M,h4,LANE,LANE,10)
head(M+20,y+40,'4','Engineering assurance & delivery','validation, policy checks, planning and controlled deployment')
rect(M+20,y+58,W-2*M-40,34,TINT,TBOR,17)
shield(M+32,y+64,22); text(M+62,y+80,'Applies across the whole repository: every pull request to platform/, tenants/, blueprints/, modules/ and policies/',14.5,600,TEAL)
bc=[
 ('tests/',[('n','flask')],['Mocked providers','Secure and insecure fixtures','Tests for the scripts']),
 ('scripts/',[('n','term')],['check.sh: fmt, validate, test','policy-test.sh: OPA, Checkov','tflint, pipeline, GitHub setup']),
 ('.github/workflows/',[('i','github-actions')],['Plan and apply, in layer order','Policy, security and cost checks','Keyless cloud auth via OIDC']),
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
    for j,l in enumerate(lines): text(x+16,cy4+62+j*25,l,16.5,500,INK if j==0 else SUB)
H=y4+h4+46
text(M,H-18,'Reference architecture',14,500,SUB)
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: repository architecture','Repository architecture. 1 Architecture and design: docs. 2 Tenant vending: requests, read by scripts/vend.py, which writes tenants, which call blueprints, which call modules. 3 Multi-cloud platform foundation: policies applying to platform and tenants, platform layers 00 to 60 in AWS, Azure and Google Cloud, and the shared Entra identity foundation; tenants consume platform outputs. 4 Engineering assurance and delivery: tests, scripts, workflows, team repo template and agent rules, applied across the repository.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/map.svg')
open(out,'w').write(svg)
