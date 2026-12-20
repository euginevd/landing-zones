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
def ctext(x,y,s,size=16,w=500,fill=INK):
    for j,l in enumerate(s.split('\n')): text(x,y+j*(size+3),l,size,w,fill,'middle')
def dash(x1,y1,x2,y2):
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{MUTE}" stroke-width="2" stroke-dasharray="6 6"/>')
def warnless_gate(x,y,w,label): gate(x,y,w,label)

text(M,70,'Multi-cloud landing zones: platform overview',38,700)
text(M,104,'A governed delivery pipeline, three cloud-native landing zones and one set of guardrails across AWS, Azure and Google Cloud.',17,500,SUB)
lx=W-M-640; ly=78
line(lx,ly-5,lx+46,ly-5); text(lx+58,ly,'Keyless deployment (OIDC)',15,500,SUB)
gx=lx+268; rect(gx,ly-21,150,30,TINT,TEAL,15,None,1.4); shield(gx+8,ly-17,20); text(gx+34,ly-1,'Approval gate',14,600,TEAL)
dash(lx+452,ly-5,lx+498,ly-5); text(lx+510,ly,'Connected',15,500,SUB)

# 1 Governed delivery pipeline
y1=136; h1=214
rect(M,y1,W-2*M,h1,LANE,LANE,10)
head(M+20,y1+40,'1','Governed delivery pipeline','every change is a reviewed pull request, applied by the pipeline (the vending diagram has the full flow)')
steps=[(['servicenow','github'],'Request','A ServiceNow ticket or a pull','request: one YAML file per app','Business approval'),
(['opa'],'Validate & place','Schema, OPA placement,','guardrail and cost checks',None),
(['github'],'Review & merge','Platform team confirms the','cloud and merges the PR','Platform approval'),
(['github-actions'],'Deploy','Plans, waits for approval, then','applies with no stored keys','Production approval')]
g1=56; cw1=(W-2*M-40-3*g1)/4; cy1=y1+60; ch1=136
for i,(ics,t,a,b,gt) in enumerate(steps):
    x=M+20+i*(cw1+g1); hl=(i==3)
    rect(x,cy1,cw1,ch1,'#fff',TEAL if hl else BOR,8,None,2.2 if hl else 1.3)
    ix=x+16
    for h in ics: img(h,ix,cy1+14,30); ix+=36
    text(ix+4,cy1+36,t,19,700)
    text(x+16,cy1+64,a,16,500); text(x+16,cy1+84,b,16,500,SUB)
    if gt: gate(x+14,cy1+ch1-44,len(gt)*8.4+50,gt)
    if i<3: line(x+cw1+4,cy1+ch1/2,x+cw1+g1-6,cy1+ch1/2)
dx=M+20+3*(cw1+g1)+cw1/2

# 2 Cloud landing zones
y2=y1+h1+76; lw=200
px=M+20; colw=(W-2*M-40-lw)/3; top=y2+164
rows=[('Organisation','and guardrails',[
  [('aws-organizations','Organizations'),('aws-control-tower','Control Tower'),('aws-scp','SCPs, RCPs')],
  [('azure-management-groups','Mgmt groups'),('azure-policy','Azure Policy')],
  [('gcp-project','Folders'),('gcp-security','Org Policy,\nIAM deny')]]),
 ('Identity','and access',[
  [('entra-id','Entra\nfederation'),('aws-iam-identity-center','Identity Center')],
  [('entra-id','Entra ID'),('azure-pim','PIM'),('azure-managed-identity','Managed IDs')],
  [('entra-id','Entra\nfederation'),('gcp-security','PAM')]]),
 ('Hub','network',[
  [('aws-cloud-wan','Cloud WAN'),('aws-network-firewall','Network\nFirewall')],
  [('azure-virtual-wan','Virtual WAN'),('azure-firewall','Azure Firewall')],
  [('gcp-vpc','Shared VPC'),('gcp-ngfw','Cloud NGFW')]]),
 ('Security &','observability',[
  [('aws-cloudtrail','CloudTrail'),('aws-guardduty','GuardDuty'),('aws-security-hub','Security Hub'),('aws-kms','KMS')],
  [('azure-log-analytics','Log Analytics'),('azure-defender','Defender'),('azure-key-vault','Key Vault')],
  [('gcp-log-sinks','Log sinks'),('gcp-scc','SCC'),('gcp-kms','Cloud KMS')]]),
 ('Workload','landing zone',[
  [('aws-account','Account'),('aws-vpc','VPC'),('aws-backup','Backup')],
  [('azure-subscription','Subscription'),('azure-vnet','VNet'),('azure-backup','Backup')],
  [('gcp-project','Project'),('gcp-vpc','VPC subnet'),('gcp-project','Backup and DR')]]),
 ('AI & agent','workloads',[
  [('aws-bedrock','Bedrock'),('aws-agentcore','AgentCore')],
  [('azure-foundry','Foundry Agents'),('azure-api-management','API Mgmt')],
  [('gcp-agent-runtime','Agent Runtime'),('gcp-apigee','Apigee')]]),
]
rowh=114; h2=164+len(rows)*rowh+30
rect(M,y2,W-2*M,h2,'#fff',TEAL,10,None,2.4)
head(M+20,y2+40,'2','Cloud landing zones','platform/   each cloud uses its own native services',25)
clouds=[('aws','AWS','Control Tower, SRA','#FFF6E8','#EDC27E'),('azure','Azure','Azure Landing Zones','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','Enterprise foundations','#EEF7F0','#A9D6B6')]
py=y2+62; chh=h2-82
for c,(h,n,s,f,st) in enumerate(clouds):
    cx=px+lw+c*colw
    rect(cx+5,py,colw-10,chh,f,st,8,None,1.6)
    img(h,cx+22,py+16,44); text(cx+78,py+48,n,24,700); text(cx+colw-22,py+46,s,15,500,SUB,'end')
    o.append(f'<line x1="{cx+22}" y1="{py+80}" x2="{cx+colw-22}" y2="{py+80}" stroke="#0000001F"/>')
ai=len(rows)-1
for r,(a,b,cells) in enumerate(rows):
    ry=top+r*rowh
    if r>0:
        d=' stroke-dasharray="5 5"' if r==ai else ''
        o.append(f'<line x1="{px}" y1="{ry-8}" x2="{px+lw-16}" y2="{ry-8}" stroke="{RULE}"{d}/>')
        for c in range(3):
            cx=px+lw+c*colw; o.append(f'<line x1="{cx+22}" y1="{ry-8}" x2="{cx+colw-22}" y2="{ry-8}" stroke="{"#00000040" if r==ai else "#00000014"}"{d}/>')
    text(px+4,ry+38,a,19,600); text(px+4,ry+62,b,17,500,SUB)
    if r==ai: chip(px+4,ry+74,'Optional blueprint',fill=TINT,stroke=TBOR,col=TEAL,mono=False,size=13)
    for c,items in enumerate(cells):
        cx=px+lw+c*colw; cell=(colw-40)/4
        for k,(h,t) in enumerate(items):
            mx=cx+20+cell*k+cell/2
            img(h,mx-22,ry+4,44); ctext(mx,ry+72,t,16)
# keyless deployment from the pipeline into each cloud
busy=y1+h1+30
line(dx,cy1+ch1+2,dx,busy,head=False)
xs=[px+lw+c*colw+colw/2 for c in range(3)]
line(min(xs),busy,dx,busy,head=False)
for xx in xs:
    line(xx,busy,xx,y2-4)
    tag(xx+10,busy+6,'Keyless deployment (OIDC)',anchor='start',mono=False,size=13)
o.append(f'<circle cx="{dx}" cy="{busy}" r="5" fill="{TEAL}"/>')

# 3 Enterprise shared services
y3=y2+h2+64; h3=208
rect(M,y3,W-2*M,h3,LANE,MUTE,10,'6 6',1.3)
head(M+20,y3+40,'3','Enterprise shared services','run by the enterprise and connected to every cloud, not deployed here')
for xx in xs:
    dash(xx,y2+h2+4,xx,y3-2); tag(xx+10,y2+h2+20,'connected',anchor='start',mono=False,size=13,fill=PAPER)
groups=[('HYBRID LINKS','to on-premises',[('aws-direct-connect','Direct Connect'),('azure-expressroute','ExpressRoute'),('gcp-interconnect','Interconnect')],[]),
('SECURITY OPERATIONS','read-only identity per tool',[('azure-sentinel','Sentinel SIEM')],['Wiz','Cortex XDR','Qualys']),
('PLATFORM TOOLS','monitoring, secrets, packages',[('datadog','Datadog'),('vault','Vault'),('jfrog','Artifactory')],['Venafi'])]
gw=[(W-2*M-40-32)*f for f in (0.3,0.34,0.36)]
x=M+20; cy3=y3+60
for i,(t,sub,ics,chips) in enumerate(groups):
    w=gw[i]; rect(x,cy3,w,128,'#fff',BOR,8,None,1.3); text(x+16,cy3+26,t,13,600,SUB,mono=True,ls='0.5'); text(x+w-16,cy3+26,sub,14,500,SUB,'end')
    n=len(ics)+(1 if chips else 0); cell=(w-24)/max(n,1)
    for k,(h,lab) in enumerate(ics):
        mx=x+12+cell*k+cell/2; img(h,mx-20,cy3+42,40); ctext(mx,cy3+106,lab,16)
    if chips:
        cx0=x+12+cell*len(ics)+6; ch=len(chips)
        for j,s in enumerate(chips): chip(cx0,cy3+48+j*28+(14 if ch==1 else 0),s,w=cell-18,mono=False,size=14.5)
    x+=w+16

# 4 Common governance & security
y4=y3+h3+28; h4=222
rect(M,y4,W-2*M,h4,TINT,TEAL,10,None,1.6)
head(M+20,y4+40,'4','Common governance & security','written once, enforced with each cloud\'s native controls, applied to every cloud')
cy4=y4+60; ch4=142; g4=16; cws=[660,(W-2*M-40-660-2*g4)*0.55,0]; cws[2]=W-2*M-40-cws[0]-cws[1]-2*g4
x=M+20; rect(x,cy4,cws[0],ch4,'#fff',TBOR,8,None,1.3)
shield(x+16,cy4+16,32); text(x+60,cy4+40,'14 guardrails, GR-01 to GR-14',19,700); text(x+cws[0]-16,cy4+40,'policies/',16,600,TEAL,'end',mono=True)
text(x+16,cy4+72,'SCPs and RCPs, Azure Policy, Org Policy and IAM deny,',16,500)
text(x+16,cy4+94,'checked again on every plan by OPA and Checkov',16,500,SUB)
text(x+16,cy4+124,'Control mappings',14,600,SUB); fx=x+142
for s in ['CPS 234','CPS 230','ISM','Essential Eight','CIS']: fx+=chip(fx,cy4+107,s,fill=TINT,stroke=TBOR,col=TEAL)+8
x+=cws[0]+g4; rect(x,cy4,cws[1],ch4,'#fff',TBOR,8,None,1.3)
img('entra-id',x+16,cy4+14,34); text(x+60,cy4+40,'Shared identity',19,700); text(x+cws[1]-16,cy4+40,'platform/shared/entra',16,600,TEAL,'end',mono=True)
text(x+16,cy4+72,'One Entra ID tenant, federated to all three',16,500)
text(x+16,cy4+94,'clouds, with admin access through PIM.',16,500)
x+=cws[1]+g4; rect(x,cy4,cws[2],ch4,'#fff',TBOR,8,None,1.3)
nic('map',x+16,cy4+18,28); text(x+56,cy4+40,'Data residency',19,700)
text(x+16,cy4+72,'Australian customer data stays',16,500); text(x+16,cy4+94,'in Sydney and Melbourne.',16,500); text(x+16,cy4+116,'Singapore holds none (GR-01, GR-08).',16,500,SUB)

H=y4+h4+46
text(M,H-18,'Reference architecture',14,500,SUB)
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: platform overview','Architecture overview. 1 Governed delivery pipeline: a ServiceNow or GitHub request with business approval, validated and placed by schema and OPA checks, reviewed and merged with platform approval, then deployed by the pipeline after production approval, keyless through OIDC. 2 Cloud landing zones on AWS, Azure and Google Cloud, each with its own native services for organisation and guardrails, identity and access with Entra federation, hub network, security and observability, the workload landing zone, and optional AI and agent workloads. 3 Enterprise shared services, connected to every cloud but not deployed here: hybrid links, security operations and platform tools. 4 Common governance and security: 14 guardrails with control mappings to APRA CPS 234 and CPS 230, the ISM, Essential Eight and CIS; shared Entra identity; Australian customer data kept in Australia.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/overview.svg')
open(out,'w').write(svg)
