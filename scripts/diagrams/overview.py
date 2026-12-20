#!/usr/bin/env python3
"""Draws docs/images/overview.svg, the end-to-end architecture overview.

usage: python3 scripts/diagrams/overview.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/overview.svg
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

# ---- the diagram ----
def ctext(x,y,s,size=14.5,w=500,fill=INK):
    for j,l in enumerate(s.split('\n')): text(x,y+j*(size+3),l,size,w,fill,'middle')

text(M,70,'Enterprise multi-cloud landing zones',38,700)
text(M,104,'One way in, three cloud-native landing zones, one set of guardrails across AWS, Azure and Google Cloud.',17,500,SUB)
lx=W-M-610; ly=78
line(lx,ly-5,lx+46,ly-5); text(lx+58,ly,'Deploys through OIDC',15,500,SUB)
shield(lx+246,ly-17,22); text(lx+274,ly,'Applies to every cloud',15,600,TEAL)
line(lx+470,ly-5,lx+516,ly-5,dash='6 6',head=False,c=MUTE); text(lx+528,ly,'Connected',15,500,SUB)

# 1 One way in
y1=136; h1=176
rect(M,y1,W-2*M,h1,LANE,LANE,10)
head(M+20,y1+40,'1','One way in','every change is a reviewed pull request, applied by the pipeline (the vending diagram has the full flow)')
steps=[(['servicenow','github'],None,'Request','ServiceNow or GitHub','One YAML file per app'),
(['opa'],None,'Validate & place','Schema, OPA placement,','guardrail and cost checks'),
([],'gate','Approve','Business, platform and','production approval'),
(['github-actions'],None,'Deploy','Pipeline plans and applies','OIDC, no stored cloud keys')]
g1=56; cw1=(W-2*M-40-3*g1)/4; cy1=y1+60; ch1=96
for i,(ics,nk,t,a,b) in enumerate(steps):
    x=M+20+i*(cw1+g1); hl=(i==3)
    rect(x,cy1,cw1,ch1,'#fff',TEAL if hl else BOR,8,None,2.2 if hl else 1.3)
    ix=x+16
    for h in ics: img(h,ix,cy1+16,30); ix+=36
    if nk: shield(ix,cy1+15,30); ix+=36
    text(ix+4,cy1+38,t,19,700)
    text(x+16,cy1+66,a,16,500); text(x+16,cy1+86,b,16,500,SUB)
    if i<3: line(x+cw1+4,cy1+ch1/2,x+cw1+g1-6,cy1+ch1/2)
dx=M+20+3*(cw1+g1)+cw1/2

# 2 Three landing zones
y2=y1+h1+70; lw=196
px=M+20; colw=(W-2*M-40-lw)/3; top=y2+150
rows=[('Organisation','and guardrails',[
  [('aws-organizations','Organizations'),('aws-control-tower','Control Tower'),('aws-scp','SCPs, RCPs')],
  [('azure-management-groups','Mgmt groups'),('azure-policy','Azure Policy')],
  [('gcp-project','Folders'),('gcp-security','Org Policy,\nIAM deny')]]),
 ('Identity','and access',[
  [('aws-iam-identity-center','Identity Center')],
  [('azure-pim','PIM'),('azure-managed-identity','Managed IDs')],
  [('gcp-security','Entra sign-in,\nPAM')]]),
 ('Hub','network',[
  [('aws-cloud-wan','Cloud WAN'),('aws-network-firewall','Network\nFirewall')],
  [('azure-virtual-wan','Virtual WAN'),('azure-firewall','Azure Firewall')],
  [('gcp-vpc','Shared VPC'),('gcp-ngfw','Cloud NGFW')]]),
 ('Logging,','detection, keys',[
  [('aws-cloudtrail','CloudTrail'),('aws-guardduty','GuardDuty'),('aws-security-hub','Security Hub'),('aws-kms','KMS')],
  [('azure-log-analytics','Log Analytics'),('azure-defender','Defender'),('azure-key-vault','Key Vault')],
  [('gcp-log-sinks','Log sinks'),('gcp-scc','SCC'),('gcp-kms','Cloud KMS')]]),
 ('Vended','workload',[
  [('aws-account','Account'),('aws-vpc','VPC'),('aws-backup','Backup')],
  [('azure-subscription','Subscription'),('azure-vnet','VNet'),('azure-backup','Backup')],
  [('gcp-project','Project'),('gcp-vpc','VPC subnet')]]),
 ('AI','and agents',[
  [('aws-bedrock','Bedrock'),('aws-agentcore','AgentCore')],
  [('azure-foundry','Foundry Agents'),('azure-api-management','API Mgmt')],
  [('gcp-agent-runtime','Agent Runtime'),('gcp-apigee','Apigee')]]),
]
rowh=100; h2=150+len(rows)*rowh+34
rect(M,y2,W-2*M,h2,'#fff',TEAL,10,None,2.4)
head(M+20,y2+40,'2','Three cloud-native landing zones','platform/   each cloud uses its own services, not a lowest common denominator',25)
clouds=[('aws','AWS','Control Tower, SRA','#FFF6E8','#EDC27E'),('azure','Azure','Azure Landing Zones','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','Enterprise foundations','#EEF7F0','#A9D6B6')]
py=y2+62; chh=h2-82
for c,(h,n,s,f,st) in enumerate(clouds):
    cx=px+lw+c*colw
    rect(cx+5,py,colw-10,chh,f,st,8,None,1.4)
    img(h,cx+22,py+18,34); text(cx+66,py+42,n,19,700); text(cx+colw-22,py+42,s,14,500,SUB,'end')
    o.append(f'<line x1="{cx+22}" y1="{py+70}" x2="{cx+colw-22}" y2="{py+70}" stroke="#00000018"/>')
for r,(a,b,cells) in enumerate(rows):
    ry=top+r*rowh
    if r>0:
        o.append(f'<line x1="{px}" y1="{ry-6}" x2="{px+lw-16}" y2="{ry-6}" stroke="{RULE}"/>')
        for c in range(3):
            cx=px+lw+c*colw; o.append(f'<line x1="{cx+22}" y1="{ry-6}" x2="{cx+colw-22}" y2="{ry-6}" stroke="#00000014"/>')
    text(px+4,ry+36,a,17,600); text(px+4,ry+58,b,16,500,SUB)
    for c,items in enumerate(cells):
        cx=px+lw+c*colw; cell=(colw-40)/4
        for k,(h,t) in enumerate(items):
            mx=cx+20+cell*k+cell/2
            img(h,mx-19,ry+6,38); ctext(mx,ry+66,t,14.5)
# OIDC deploy from step 1 into each cloud
busy=y1+h1+30
line(dx,cy1+ch1+2,dx,busy,head=False)
xs=[px+lw+c*colw+colw/2 for c in range(3)]
pth(f'M{xs[0]} {busy} L{dx} {busy}',head=False); line(min(xs),busy,max(xs),busy,head=False)
for xx in xs:
    line(xx,busy,xx,y2-4)
    tag(xx+10,busy+6,'OIDC deploy',anchor='start')
o.append(f'<circle cx="{dx}" cy="{busy}" r="5" fill="{TEAL}"/>')

# 3 One intent across every cloud
y3=y2+h2+64; h3=214
rect(M,y3,W-2*M,h3,TINT,TEAL,10,None,1.6)
head(M+20,y3+40,'3','One intent across every cloud','written once, enforced with each cloud\'s native controls')
for xx in xs:
    line(xx,y3-4,xx,y2+h2+6,dash='1.5 6',sw=3.2)
    o[-1]=o[-1].replace('stroke-linecap="butt"','stroke-linecap="round"')
cy3=y3+60; ch3=134; g3=16; cws=[640,(W-2*M-40-640-2*g3)*0.58,0]; cws[2]=W-2*M-40-cws[0]-cws[1]-2*g3
x=M+20; rect(x,cy3,cws[0],ch3,'#fff',TBOR,8,None,1.3)
shield(x+16,cy3+16,32); text(x+60,cy3+40,'14 guardrails, GR-01 to GR-14',19,700); text(x+cws[0]-16,cy3+40,'policies/',16,600,TEAL,'end',mono=True)
text(x+16,cy3+72,'SCPs and RCPs, Azure Policy, Org Policy and IAM deny,',16,500)
text(x+16,cy3+94,'checked again on every plan by OPA and Checkov',16,500,SUB)
fx=x+16
for s in ['CPS 234','CPS 230','ISM','Essential Eight','CIS']: fx+=chip(fx,cy3+104,s,fill=TINT,stroke=TBOR,col=TEAL)+8
x+=cws[0]+g3; rect(x,cy3,cws[1],ch3,'#fff',TBOR,8,None,1.3)
img('entra-id',x+16,cy3+14,34); text(x+60,cy3+40,'Shared identity',19,700); text(x+cws[1]-16,cy3+40,'platform/shared/entra',16,600,TEAL,'end',mono=True)
text(x+16,cy3+72,'One Entra ID tenant signs people in to all three',16,500)
text(x+16,cy3+94,'clouds, with admin access through PIM.',16,500)
x+=cws[1]+g3; rect(x,cy3,cws[2],ch3,'#fff',TBOR,8,None,1.3)
nic('map',x+16,cy3+18,28); text(x+56,cy3+40,'Data in Australia',19,700)
text(x+16,cy3+72,'Customer data in Sydney',16,500); text(x+16,cy3+94,'and Melbourne. Singapore',16,500); text(x+16,cy3+116,'holds none (GR-01, GR-08).',16,500,SUB)

# 4 Bank shared services
y4=y3+h3+28; h4=196
rect(M,y4,W-2*M,h4,LANE,MUTE,10,'6 6',1.3)
head(M+20,y4+40,'4','Bank shared services','run by the bank and connected with a read-only identity per tool per cloud, not deployed here')
groups=[('Hybrid links',[('aws-direct-connect','Direct Connect'),('azure-expressroute','ExpressRoute'),('gcp-interconnect','Interconnect')],[]),
('Security operations',[('azure-sentinel','Sentinel SIEM')],['Wiz','Cortex XDR','Qualys']),
('Platform tools',[('datadog','Datadog'),('vault','Vault'),('jfrog','Artifactory')],['Venafi'])]
gw=[(W-2*M-40-32)*f for f in (0.3,0.34,0.36)]
x=M+20; cy4=y4+60
for i,(t,ics,chips) in enumerate(groups):
    w=gw[i]; rect(x,cy4,w,116,'#fff',BOR,8,None,1.3); text(x+16,cy4+26,t,13,600,SUB,mono=True,ls='0.5')
    n=len(ics)+(1 if chips else 0); cell=(w-24)/max(n,1)
    for k,(h,lab) in enumerate(ics):
        mx=x+12+cell*k+cell/2; img(h,mx-17,cy4+40,34); ctext(mx,cy4+96,lab,14.5)
    if chips:
        cx0=x+12+cell*len(ics)+8
        for j,s in enumerate(chips): chip(cx0,cy4+38+j*26,s,w=cell-24,mono=False,size=14)
    x+=w+16

H=y4+h4+46
text(M,H-18,'Reference architecture',14,500,SUB)
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Enterprise multi-cloud landing zones','Architecture overview. 1 One way in: a request from ServiceNow or GitHub, validated and placed by schema and OPA checks, approved, then deployed by the pipeline through OIDC with no stored cloud keys. 2 Three cloud-native landing zones, AWS, Azure and Google Cloud, each with organisation and guardrails, identity, hub network, logging and keys, the vended workload, and AI and agent services. 3 One intent across every cloud: 14 guardrails mapped to APRA CPS 234 and CPS 230, the ISM, Essential Eight and CIS; shared Entra identity with PIM; customer data kept in Australia. 4 Bank shared services, connected but not deployed: hybrid links, security operations and platform tools.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/overview.svg')
open(out,'w').write(svg)
