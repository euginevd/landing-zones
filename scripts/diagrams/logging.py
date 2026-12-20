#!/usr/bin/env python3
"""Draws docs/images/logging.svg, logging and detection across AWS, Azure and Google Cloud.

usage: python3 scripts/diagrams/logging.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/logging.svg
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
'bell':'<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.9 1.9 0 0 0 3.4 0"/>',
'lock':'<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
'search':'<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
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
BOR='#BFCAC6'; AMB_F='#FBF1E1'; AMB_S='#E2B66C'; AMB_T='#7A5410'; SUB='#3F4A47'; TINT='#EEF5F5'
W=1800; M=40; SW=4.8
def pathT(d,dash=None,sw=SW):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<path d="{d}" fill="none" stroke="{TEAL}" stroke-width="{sw}" stroke-linejoin="round"{ds} marker-end="url(#ah)"/>')
def circ(x,y,n):
    o.append(f'<circle cx="{x}" cy="{y}" r="15" fill="{TEAL}"/>'); text(x,y+5.5,n,15,600,'#fff','middle')
def shield(x,y,s=18,c=TEAL):
    sc=s/24; o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="{TINT}" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4" fill="none"/></g>')
def control(x,y,w,label):
    rect(x,y,w,32,TINT,TEAL,16,None,1.6); shield(x+9,y+6,20); text(x+36,y+21,label,14,600,TEAL)
def alert(x,y,w,label):
    rect(x,y,w,32,AMB_F,AMB_S,16,None,1.2)
    o.append(f'<g transform="translate({x+11},{y+7}) scale(.75)" fill="none" stroke="{AMB_T}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{P["bell"]}</g>')
    text(x+36,y+21,label,14,500,AMB_T)
def tag(x,y,s,right=True):
    w=len(s)*8.5+24; x=x-w if right else x
    rect(x,y,w,28,TINT,'#B9D6D8',14); text(x+w/2,y+19,s,14,400,TEAL,'middle',mono=True); return w
def row(x,y,kind,h,a,b):
    if kind=='i': img(h,x,y+2,28)
    else: nic(h,x+2,y+4,24)
    text(x+40,y+15,a,16,600); text(x+40,y+36,b,14,500,SUB)

# header
text(M,70,'Multi-cloud landing zones: logging and detection',38,700)
lx=1284; ly0=50
control(lx,ly0,120,'Control')
o.append(f'<line x1="{lx+138}" y1="{ly0+16}" x2="{lx+188}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="4.8" marker-end="url(#ah)"/>'); text(lx+196,ly0+21,'Logs',14,500,SUB)
o.append(f'<line x1="{lx+254}" y1="{ly0+16}" x2="{lx+304}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="3.2" stroke-dasharray="8 6" marker-end="url(#ah)"/>'); text(lx+312,ly0+21,'Findings',14,500,SUB)
text(M,104,'How security logs are collected, retained, correlated and acted on, in AWS, Azure and Google Cloud.',17,500,SUB)

LW=172; X0=M+LW+12; GAP=24; CW=(W-M-X0-2*GAP)/3; GUT=46; CC=CW-GUT
def colx(c): return X0+c*(CW+GAP)
# cloud column headings
HY=128
# lanes
CH=262; LH=CH+28; L1=HY+52
lanes=[('1','Collect',['Every account,','subscription and','project.','Protected against','unauthorised','changes']),
       ('2',['Retain and','protect'],['Central, encrypted,','seven years by','bank policy']),
       ('3','Detect',['Required native','detection services','enabled from','day one']),
       ('4','Correlate',['One SIEM,','detection as','code']),
       ('5','Respond',['Triage, evidence','and lessons, in','a loop'])]
LHS=[LH,LH,LH-44,326,250]
ys=[]; y=L1
for k,(n,t,sub) in enumerate(lanes):
    h=LHS[k]; ys.append(y)
    rect(M,y,W-2*M,h,'#ECF0EE','#ECF0EE',10)
    rect(M+10,y+10,LW-10,h-20,TINT,'#B9D6D8',8)
    circ(M+41,y+41,n)
    tl=[t] if isinstance(t,str) else t
    for j,l in enumerate(tl): text(M+26,y+92+j*27,l,24,700)
    for j,l in enumerate(sub): text(M+26,y+120+(len(tl)-1)*27+j*21,l,15,500,SUB)
    y+=h+14
# cloud columns: tinted, logo and name as the header
COLS=[('aws','AWS','#FFF6E8','#EDC27E'),('azure','Azure','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','#EEF7F0','#A9D6B6')]
for c,(lg,n,fill,st) in enumerate(COLS):
    cx0=colx(c)-8; cw0=CW+16 if c<2 else CW+6
    rect(cx0,HY-10,cw0,ys[2]+LHS[2]-HY+2,fill,st,10,None,1.4)
    img(lg,colx(c)+8,HY-1,38); text(colx(c)+58,HY+26,n,24,700)

def card(x,y,w,title,rows,pill=None,chip=None,h=CH,hl=False):
    y=y+14
    rect(x,y,w,h,'#fff',TEAL if hl else BOR,8,None,2 if hl else 1.3)
    text(x+16,y+36,title,18,700)
    if chip: tag(x+w-14,y+16,chip)
    o.append(f'<line x1="{x+16}" y1="{y+56}" x2="{x+w-16}" y2="{y+56}" stroke="{RULE}"/>')
    for j,(kind,ic,a,b) in enumerate(rows): row(x+16,y+68+j*48,kind,ic,a,b)
    if pill: (control if pill[0]=='c' else alert)(x+12,y+h-46,w-24,pill[1])
    return x,y

C1=[('Every account',None,[('i','aws-cloudtrail','Organisation CloudTrail','Management events and configured data events'),
                          ('i','aws-config','AWS Config','Centralised configuration and compliance visibility'),
                          ('i','aws-vpc-flow-logs','Network and service logs','VPC flow, DNS, S3 data, EKS audit, WAF')],('c','GR-06: SCP protects log settings')),
    ('Every subscription',None,[('i','azure-monitor','Resource diagnostic settings','With Azure Monitor Agent where applicable, by policy'),
                               ('i','azure-log-analytics','Activity logs','Subscription diagnostic setting, from day one'),
                               ('i','entra-id','Entra ID diagnostic settings','Tenant level: sign-ins, audit, Graph activity')],('c','GR-06: Azure Policy protects log settings')),
    ('Every project',None,[('i','gcp-logging','Organisation log sinks','Audit, VPC flow, DNS and firewall logs'),
                          ('n','spec','Data Access audit logs','Explicitly enabled for services with customer data'),
                          ('n','check','Cloud Identity sign-ins','Caught by the same sinks')],('c','GR-06: IAM deny protects log sinks'))]
C2=[('sec-log-archive account',None,[('i','aws-s3','Sydney, Melbourne, Singapore archives','Singapore holds no Australian customer data'),
                                     ('i','aws-security-lake','Amazon Security Lake','OCSF store for Wiz and investigation'),
                                     ('i','aws-kms','KMS key per region','Encrypts the buckets and the lake')],('c','Object Lock in compliance mode')),
    ('Two workspaces, one archive',None,[('i','azure-log-analytics','law-lz-ops-syd','Operations, in infra-management, 90 days'),
                               ('i','azure-sentinel','law-lz-sentinel-syd','Security, in sec-security-tooling, 365 days'),
                               ('i','azure-storage','Immutable archive','Activity and Entra logs, key in Key Vault')],('c','Immutable storage and delete locks')),
    ('sec-log-archive project',None,[('i','gcp-logging','lz-audit log bucket','Log Analytics on for queries'),
                                     ('i','gcp-kms','Customer-managed key','HSM key, rotated every 90 days'),
                                     ('i','gcp-pubsub','Pub/Sub topics','For Sentinel, stored in Sydney and Melbourne')],('c','Bucket retention locked'))]
C3=[('sec-security-tooling account',None,[('i','aws-guardduty','GuardDuty','Required protection plans across enabled regions'),
                                     ('i','aws-security-hub','Security Hub','FSBP and CIS, every region linked to Sydney'),
                                     ('i','aws-inspector','Inspector, Macie, Detective','Vulnerabilities, sensitive data, investigation')],None),
    ('Every subscription',None,[('i','azure-defender','Defender for Cloud','Plans switched on by ALZ policy'),
                               ('n','check','Regulatory compliance','Security benchmark and regulatory control assessments'),
                               ('n','bot','Microsoft Defender for AI Services','Threat protection for Microsoft Foundry')],None),
    ('Organisation',None,[('i','gcp-scc','Security Command Center','Enterprise tier, sees every project'),
                          ('n','check','Posture and threat findings','CIS benchmark and threat detection'),
                          ('n','bot','SCC AI Protection','Threat findings for AI agents and models')],None)]
for li,C in enumerate([C1,C2,C3]):
    for c,(t,chip,rows,pill) in enumerate(C):
        card(colx(c),ys[li],CC,t,rows,pill,chip,h=CH-44 if li==2 else CH)
# collect -> keep (logs)
for c in range(3):
    cx=colx(c)+CC/2
    pathT(f'M{cx} {ys[0]+14+CH+2} V{ys[1]+14-6}')
# keep -> sentinel (logs, in the gutter); detect -> sentinel (findings)
SY=ys[3]+14
for c in range(3):
    x=colx(c); gx=x+CC+GUT/2
    pathT(f'M{x+CC+2} {ys[1]+14+CH/2} H{gx} V{SY-6}')
    cx=x+CC/2
    pathT(f'M{cx} {ys[2]+14+CH-44+2} V{SY-6}',dash='8 6',sw=3.2)
# correlate: Sentinel across all three columns
sx=X0; sw_=W-M-14-sx; sh=LHS[3]-28
rect(sx,SY,sw_,sh,'#fff',TEAL,8,None,2)
img('azure-sentinel',sx+16,SY+14,30); text(sx+56,SY+36,'SIEM: Microsoft Sentinel',18,700)
text(sx+300,SY+36,'law-lz-sentinel-syd, for all three clouds and on-premises',15,500,SUB)
alert(sx+sw_-392,SY+14,376,'Emergency access in any cloud: alert SecOps')
o.append(f'<line x1="{sx+16}" y1="{SY+56}" x2="{sx+sw_-16}" y2="{SY+56}" stroke="{RULE}"/>')
IN=[('aws-s3','From AWS: Sentinel AWS S3 connector',[('l','Logs: CloudTrail and VPC flow from the archive'),('f','Findings: GuardDuty export to S3, own SQS queue'),('n','Federated IAM role for Sentinel ingestion, no stored keys')]),
    ('azure-log-analytics','From Azure: native and connector',[('l','Logs: diagnostic settings write to the workspace'),('f','Findings: Defender XDR connector and export'),('n','Entra ID logs land in the Sentinel workspace')]),
    ('gcp-pubsub','From Google Cloud: Google Cloud connector',[('l','Logs: organisation sink to a Pub/Sub topic'),('f','Findings: SCC notifications to a Pub/Sub topic'),('n','Pulls using workload identity federation, no stored keys')])]
for c,(ic,a,lines) in enumerate(IN):
    bx=colx(c); bw=CW-(16 if c==2 else 0)
    rect(bx+12,SY+70,bw-24,132,'#F6F8F7',RULE,8)
    img(ic,bx+26,SY+80,28); text(bx+66,SY+99,a,15,600)
    for j,(k,l) in enumerate(lines):
        yy=SY+128+j*23
        if k=='l': o.append(f'<line x1="{bx+28}" y1="{yy-5}" x2="{bx+52}" y2="{yy-5}" stroke="{TEAL}" stroke-width="3.2"/>')
        elif k=='f': o.append(f'<line x1="{bx+28}" y1="{yy-5}" x2="{bx+52}" y2="{yy-5}" stroke="{TEAL}" stroke-width="2.4" stroke-dasharray="5 4"/>')
        text(bx+66,yy,l,14,500,SUB if k=='n' else INK)
# detection as code, inside Sentinel
DY=SY+216
rect(sx+12,DY,sw_-24,sh-DY+SY-14,TINT,'#B9D6D8',8)
nic('spec',sx+28,DY+20,24); text(sx+64,DY+38,'Detection as code',16,600,TEAL)
DC=[('folder','Rules in detections/','One YAML file per rule, deployed by Terraform'),
    ('flask','Tested in CI','Sample events that must and must not fire'),
    ('clock','Ingestion health rules','Source-specific gaps and a monthly canary event')]
dw=(sw_-24-250)/3
for k,(ic,a,b) in enumerate(DC):
    xx=sx+262+k*dw
    nic(ic,xx,DY+16,24); text(xx+36,DY+30,a,15,600); text(xx+36,DY+50,b,14,500,SUB)
# respond
RY=ys[4]; RH=LHS[4]-28
R=[('SOC triage',[('i','servicenow','ITSM: ServiceNow incident','SecOps paged, severity by bank standard'),
                  ('i','azure-sentinel','Triage in Sentinel','With each cloud\'s own tools'),
                  ('i','github','Approved containment and recovery','Automation by pull request; emergency access when required')]),
   ('Immutable evidence',[('n','archive','sec-forensics in each cloud','Locked seven years, never analysed in place'),
                ('n','lock','Signed evidence manifest','SHA-256 hashes, signed with a cloud KMS key'),
                ('n','search','Chain of custody','Every hand-off logged; verified before analysis')]),
   ('Learn and improve',[('n','book','Post-incident review','Within five working days'),
                       ('n','check','Fixes become issues','Delivered by pull request'),
                       ('n','decision','Lessons become detections','New rules and tests in detections/')])]
for c,(t,rows) in enumerate(R):
    card(colx(c),RY,CW-(16 if c==2 else 0),t,rows,h=RH)
pathT(f'M{colx(0)+CC/2} {SY+sh+2} V{RY+14-6}')
for c in (0,1): pathT(f'M{colx(c)+CW+2} {RY+14+RH/2} H{colx(c+1)-6}',sw=3.2)
lx2=colx(2)+CW*0.7
pathT(f'M{lx2} {RY+14} V{SY+sh+6}',sw=3.2)
text(lx2+10,RY+4,'new rules',14,600,TEAL,mono=True)
H=RY+LHS[4]+48
text(W-M,H-16,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: logging and detection','Logging and detection in AWS, Azure and Google Cloud, side by side. Collect: organisation CloudTrail and Config, diagnostic settings by policy, and organisation log sinks, with GR-06 protecting logging against unauthorised changes. Retain and protect: a locked archive in each cloud with customer-managed keys, kept seven years by bank policy. Detect: GuardDuty and Security Hub, Defender for Cloud, and Security Command Center, with emergency access alerts to SecOps. Correlate: Microsoft Sentinel takes logs and findings from AWS through its AWS S3 connector, from Azure through diagnostic settings and the Defender XDR connector, and from Google Cloud through Pub/Sub with Entra workload identity and no long-lived credentials. Detection rules are code, tested in CI, with ingestion health rules. Respond: SOC triage, signed immutable evidence with chain of custody, and lessons that become new detections.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
pathlib.Path(sys.argv[1] if len(sys.argv)>1 else HERE.parents[1]/'docs/images/logging.svg').write_text(svg)
