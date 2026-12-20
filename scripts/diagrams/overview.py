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
def chip(x,y,s,w=None,fill='#fff',stroke=RULE,col=INK,mono=True,size=14):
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
def tag(x,y,s,anchor='middle',mono=True,size=14,fill='#fff'):
    w=len(s)*(7.7 if mono else 7.2)+18; x0=x-w/2 if anchor=='middle' else x
    rect(x0,y,w,24,fill,TBOR,12); text(x0+w/2,y+16.5,s,size,600,TEAL,'middle',mono=mono); return w
def head(x,y,n,label,sub,size=24):
    circ(x+16,y-7,n); text(x+42,y,label,size,700)
    text(x+42+len(label)*size*0.56+18,y,sub,16,500,SUB)

# ---- the diagram ----
def img2(h,x,y,w,hh): o.append(f'<image x="{x}" y="{y}" width="{w}" height="{hh}" href="{icon(h)}" preserveAspectRatio="xMidYMid meet"/>')
def dash(x1,y1,x2,y2,c=MUTE):
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{c}" stroke-width="2" stroke-dasharray="6 6"/>')
def dots(x1,y1,x2,y2,head=True):
    line(x1,y1,x2,y2,dash='1.5 6',sw=3.2,head=head); o[-1]=o[-1].replace('stroke-linecap="butt"','stroke-linecap="round"')
def card(x,y,w,h,hl=False,fill='#fff',stroke=None): rect(x,y,w,h,fill,stroke or (TEAL if hl else BOR),8,None,2.2 if hl else 1.3)

P['lock']='<rect x="4" y="10" width="16" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><circle cx="12" cy="15.5" r="1.4"/>'
P['key']='<circle cx="8" cy="14" r="4"/><path d="m11 11 9-9M17 5l2 2M15 7l2 2"/>'
P['pq']='<rect x="3" y="10" width="18" height="11" rx="2"/><path d="M7 10V7a5 5 0 0 1 10 0v3"/><path d="M8 15.5h8M12 13v5"/>'

# header and legend
text(M,70,'Multi-cloud landing zones: platform overview',38,700)
text(M,104,'Secure by design: guardrails, identity and evidence are in place before the first team arrives.',17,500,SUB)
lx=W-M-560; ly=78
line(lx,ly-5,lx+40,ly-5); text(lx+50,ly,'Keyless deploy (OIDC)',15,500,SUB)
dots(lx+226,ly-5,lx+266,ly-5,head=False); text(lx+278,ly,'Applies to all',15,600,TEAL)
dash(lx+412,ly-5,lx+452,ly-5); text(lx+464,ly,'Connected',15,500,SUB)

# 1 Governed delivery (slim; the vending image tells the full story)
y1=136; h1=134
rect(M,y1,W-2*M,h1,LANE,LANE,10)
head(M+20,y1+40,'1','Governed delivery','all infrastructure changes follow governed delivery; the account vending image shows it in full')
steps=[(['servicenow'],'Request','ServiceNow',True),(['github'],'Pull request','GitHub',False),(['opa'],'Policy checks','OPA and Checkov',False),(['github'],'Review and merge','GitHub, platform team',True),(['terraform'],'Plan, approve and apply','Terraform, GitHub Actions',True)]
g1=44; n1=len(steps); cw1=(W-2*M-40-(n1-1)*g1)/n1; cy1=y1+58; ch1=58
for i,(ics,t,tool,gt) in enumerate(steps):
    x=M+20+i*(cw1+g1); rect(x,cy1,cw1,ch1,'#fff',TEAL if i==n1-1 else BOR,12,None,2 if i==n1-1 else 1.3)
    img(ics[0],x+12,cy1+13,32); text(x+54,cy1+25,t,17,600); text(x+54,cy1+46,tool,14,500,SUB)
    if gt: shield(x+cw1-38,cy1+16,26)
    if i<n1-1: line(x+cw1+3,cy1+ch1/2,x+cw1+g1-5,cy1+ch1/2)
dx=M+20+(n1-1)*(cw1+g1)+cw1/2

# 2 Cloud landing zones
y2=y1+h1+60; lw=210
px=M+20; colw=(W-2*M-40-lw)/3
rows=[('Hierarchy','and guardrails',[
  [('aws-organizations','Organizations'),('aws-control-tower','Control Tower'),('aws-scp','SCPs and RCPs')],
  [('azure-management-groups','Management groups'),('azure-policy','Azure Policy')],
  [('gcp-administration','Folders'),('gcp-security-official','Org Policy'),('gcp-iam','IAM deny')]]),
 ('Identity','and access',[
  [('entra-id','Entra ID federation'),('aws-iam-identity-center','Identity Center'),('aws-iam','IAM roles')],
  [('entra-id','Entra ID'),('azure-pim','PIM'),('azure-managed-identity','Managed identity')],
  [('entra-id','Entra ID federation'),('gcp-iam','PAM'),('gcp-workload-identity','Workload Identity\nFederation')]]),
 ('Connectivity','hub and spoke',[
  [('aws-cloud-wan','Cloud WAN'),('aws-network-firewall','Network Firewall'),('aws-direct-connect','Direct Connect')],
  [('azure-virtual-wan','Virtual WAN'),('azure-firewall','Azure Firewall'),('azure-expressroute','ExpressRoute')],
  [('gcp-vpc-official','Shared VPC'),('gcp-ngfw','Cloud NGFW'),('gcp-interconnect','Interconnect')]]),
 ('Security','logs, detection, keys',[
  [('aws-security-lake','Security Lake'),('aws-guardduty','GuardDuty'),('aws-kms','KMS')],
  [('azure-log-analytics','Log Analytics'),('azure-defender','Defender'),('azure-key-vault','Managed HSM')],
  [('gcp-cloud-logging','Cloud Logging'),('gcp-scc','SCC'),('gcp-kms','Cloud KMS')]]),
 ('Workload','landing zone',[
  [('aws-account','Account'),('aws-vpc','VPC'),('aws-backup','Backup')],
  [('azure-subscription','Subscription'),('azure-vnet','VNet'),('azure-backup','Backup')],
  [('gcp-project-official','Project'),('gcp-vpc-official','Subnet'),('gcp-generic','Backup and DR')]]),
 ('AI and agents','optional blueprint',[
  [('aws-bedrock','Bedrock'),('aws-agentcore','AgentCore')],
  [('azure-foundry','Microsoft Foundry'),('azure-api-management','API Management')],
  [('gcp-vertex-ai','Vertex AI'),('gcp-apigee','Apigee')]]),
]
rowh=112; hdr=96; top=y2+62+hdr; chh=hdr+len(rows)*rowh+4; h2=62+chh+20+110
rect(M,y2,W-2*M,h2,'#fff',TEAL,10,None,2.4)
head(M+20,y2+40,'2','Cloud landing zones','platform/   the same building blocks in each cloud, on its own native services, in two Australian regions')
clouds=[('aws','AWS','Control Tower, SRA','#FFF6E8','#EDC27E'),('azure','Azure','Azure Landing Zones','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','Enterprise foundations','#EEF7F0','#A9D6B6')]
py=y2+62
for c,(h,n,s,f,st) in enumerate(clouds):
    cx=px+lw+c*colw
    rect(cx+5,py,colw-10,chh,f,st,10,None,1.6)
    img(h,cx+24,py+16,44); text(cx+80,py+44,n,24,700); text(cx+80,py+70,s,14,500,SUB)
    rx=cx+colw-24
    for lab in ['Melbourne','Sydney']:
        w_=len(lab)*7.6+40; rx-=w_; rect(rx,py+26,w_,28,'#fff',st,14,None,1.4); o.append(f'<circle cx="{rx+15}" cy="{py+40}" r="4" fill="{TEAL}"/>'); text(rx+26,py+45,lab,14,600); rx-=8
    text(cx+colw-24,py+76,'Primary and recovery regions',14,500,SUB,'end')
ai=len(rows)-1
for r,(a,b,cells) in enumerate(rows):
    ry=top+r*rowh
    d=' stroke-dasharray="5 5"' if r==ai else ''
    o.append(f'<line x1="{px}" y1="{ry-6}" x2="{px+lw-18}" y2="{ry-6}" stroke="{RULE}"{d}/>')
    for c in range(3):
        cx=px+lw+c*colw; o.append(f'<line x1="{cx+24}" y1="{ry-6}" x2="{cx+colw-24}" y2="{ry-6}" stroke="{"#00000033" if r==ai else "#00000014"}"{d}/>')
    if r in (0,4): text(px+4,ry+14,'BUILT FIRST' if r==0 else 'PER TEAM',14,600,TEAL,mono=True,ls='0.4')
    text(px+4,ry+40,a,19,700); text(px+4,ry+64,b,16,500,SUB)
    see={1:'identity',2:'network',3:'logging'}
    if r in see: text(px+4,ry+86,'→ see '+see[r]+' image',14,600,TEAL)
    for c,items in enumerate(cells):
        cx=px+lw+c*colw; cell=(colw-48)/3
        for k,(h,t) in enumerate(items):
            mx=cx+24+cell*k+cell/2
            img(h,mx-22,ry+8,44)
            for q,tl in enumerate(t.split('\n')): text(mx,ry+76+q*19,tl,16,600,INK,'middle')
# one identity foundation for every cloud
ey=py+chh+30; eh=78
for c in range(3):
    cx=px+lw+c*colw+colw/2; line(cx,ey-2,cx,py+chh+6)
rect(px+lw+5,ey,3*colw-10,eh,TINT,TEAL,10,None,2.2)
img('entra-id',px+lw+26,ey+18,42)
text(px+lw+84,ey+34,'Shared identity foundation',18,700); text(px+lw+84+262,ey+34,'platform/shared/entra',14,600,TEAL,mono=True)
text(px+lw+84,ey+58,'One Entra ID tenant for every cloud: phishing-resistant MFA, privileged access through PIM, independent emergency access, SailPoint groups.',16,500)
text(px+4,ey+34,'One identity',19,700); text(px+4,ey+58,'for every cloud',16,500,SUB)

# keyless deployment, shown once
line(dx,y1+h1,dx,y2-4)
_t='Keyless deploy (OIDC)'; tag(dx-14-(len(_t)*7.8+18),y1+h1+16,_t,anchor='start',mono=False,size=14)

# 3 Secure by design (left) and 4 Enterprise shared services (right)
y3=y2+h2+64; h3=556; gap=24; w3=1130; x4=M+w3+gap; w4=W-M-x4
rect(M,y3,w3,h3,TINT,TEAL,10,None,1.6)
head(M+20,y3+40,'3','Secure by design','zero trust by default, written once, applied to every cloud')
gx3=M+w3/2; dots(gx3,y3-4,gx3,y2+h2+6)
tag(gx3+12,y2+h2+18,'applies to every cloud',anchor='start',mono=False,size=14,fill=PAPER)
gc=[('shield','Guardrails first','GR-01 to GR-14',['14 guardrails live before any team','arrives. Policy checks on every','applicable plan.'],None),
('lock','Zero trust by default','GR-02, GR-12',['Phishing-resistant sign-in, no standing','admin, private workloads by default.'],None),
('key','Keyless everywhere','GR-09',['Pipelines and agents use federated,','short-lived identity. No long-lived','deployment credentials.'],None),
('archive','Evidence by default','GR-06',['Logging protected against unauthorised','changes, kept in immutable archives.'],None),
('bot','AI agent controls','GR-13',['Approved models only, tools through','a gateway, a kill switch per team.'],None),
('pq','Post-quantum readiness','keys and secrets standard',['Hybrid post-quantum key exchange where','supported, and an inventory of algorithms.'],None),
('map','Data residency','GR-01, GR-08',['Australian customer data stays in','Sydney and Melbourne.'],None),
('clock','Exceptions in Git','policies/exceptions/',['Each with an owner, approvers','and an expiry date.'],None),
('scale','Control mappings','policies/controls/',['Mapped, not certified.',None],None)]
cw3=(w3-40-2*14)/3; ch3=146
for i,(k,t,pth_,ls,badge) in enumerate(gc):
    x=M+20+(i%3)*(cw3+14); y=y3+62+(i//3)*(ch3+14); card(x,y,cw3,ch3,stroke=TBOR)
    if k=='shield': shield(x+14,y+12,28)
    else: nic(k,x+15,y+12,26)
    text(x+52,y+33,t,18,700)
    if badge: chip(x+cw3-16-(len(badge)*7.6+18),y+12,badge,fill='#FFF6E8',stroke='#EDC27E',col='#8A5A00',mono=False,size=14)
    text(x+16,y+56,pth_,14,600,TEAL,mono=True)
    if k=='scale':
        text(x+16,y+82,'Mapped to ISM Dec 2026, CPS 234,',16,500); text(x+16,y+103,'CPS 230, Essential Eight and CIS.',16,500,SUB); text(x+16,y+124,'No compliance certification implied.',16,500,SUB)
    else:
        for j,l in enumerate([l for l in ls if l]): text(x+16,y+82+j*21,l,16,500,INK if j==0 else SUB)

rect(x4,y3,w4,h3,LANE,MUTE,10,'6 6',1.4)
head(x4+20,y3+40,'4','Enterprise shared services','')
text(x4+20,y3+64,'Run by the enterprise, connected to every cloud, not deployed here',16,500,SUB)
sx=x4+w4/2; dash(sx,y3-2,sx,y2+h2+4)
tag(sx+12,y2+h2+18,'connected',anchor='start',mono=False,size=14,fill=PAPER)
groups=[('SECURITY OPERATIONS',[('azure-sentinel','SIEM','Sentinel'),('wiz','CNAPP','Wiz'),('palo-alto-networks','XDR','Cortex XDR'),('qualys','Vulnerabilities','Qualys')]),
('PLATFORM TOOLS',[('datadog','Observability','Datadog'),('servicenow','ITSM','ServiceNow'),('jfrog','Artifacts','Artifactory'),('n:cert','Certificates','Venafi')]),
('IDENTITY AND KEYS',[('n:users','Governance','SailPoint'),('n:lock','PAM and secrets','CyberArk'),('n:dir','Directory','Active Directory'),('n:hsm','Key manager','CipherTrust')])]
P['dc']='<rect x="4" y="3" width="16" height="18" rx="1.5"/><path d="M8 7h8M8 11h8M8 15h8"/><circle cx="16" cy="18" r=".6"/>'
P['cert']='<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M7 9h10M7 12h6"/><circle cx="17" cy="17" r="3"/><path d="M15.5 19.5 15 23l2-1 2 1-.5-3.5"/>'
P['users']='<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14a6 6 0 0 1 3.5 6"/>'
P['dir']='<rect x="9" y="2" width="6" height="5" rx="1"/><rect x="2" y="17" width="6" height="5" rx="1"/><rect x="16" y="17" width="6" height="5" rx="1"/><path d="M12 7v5M5 17v-5h14v5"/>'
P['hsm']='<rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="9" cy="12" r="2.5"/><path d="M11.5 12H18M15.5 12v2.5"/>'
gy=y3+82; gh=120
for i,(t,items) in enumerate(groups):
    y=gy+i*(gh+10)
    rect(x4+20,y,w4-40,gh,'#fff',BOR,8,None,1.2)
    text(x4+36,y+24,t,14,600,SUB,mono=True,ls='0.4')
    cell=(w4-40-20)/4
    for k,(h,cat,tool) in enumerate(items):
        mx=x4+30+cell*k+cell/2
        if h=='wiz': img2(h,mx-26,y+44,52,26)
        elif h.startswith('n:'): nic(h[2:],mx-14,y+43,28,c=TEAL)
        else: img(h,mx-15,y+42,30)
        text(mx,y+92,cat,14,600,INK,'middle'); text(mx,y+110,tool,14,500,SUB,'middle')
yy=gy+3*(gh+10); hh=y3+h3-20-yy
rect(x4+20,yy,w4-40,hh,'#fff',BOR,8,None,1.2); nic('dc',x4+36,yy+(hh-28)/2,28)
text(x4+78,yy+hh/2-3,'On-premises data centres',16,700); text(x4+78,yy+hh/2+17,'reached over the hybrid links in each cloud',14,500,SUB)

H=y3+h3+46
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: platform overview','Secure by design landing zones. 1 Governed delivery pipeline: a ServiceNow request with business approval, a pull request with one YAML file per app, policy checks, review and merge with platform approval, then Terraform plan and apply through GitHub Actions after production approval, deploying keyless through OIDC. 2 Cloud landing zones in AWS, Azure and Google Cloud, each with the same building blocks built on native services: hierarchy and guardrails, identity and access with Entra, hub and spoke connectivity with hybrid links, security logs, detection and keys, the workload landing zone, and an optional AI and agents blueprint. 3 Common governance and security applied to every cloud: guardrails as code, control mappings to APRA CPS 234 and CPS 230, the ISM, Essential Eight and CIS, exceptions in Git, shared Entra identity, Australian data residency, and tags and cost. 4 Enterprise shared services connected to every cloud but not deployed here: security operations, platform tools and on-premises data centres.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/overview.svg')
open(out,'w').write(svg)
