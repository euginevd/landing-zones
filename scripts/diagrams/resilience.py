#!/usr/bin/env python3
"""Draws docs/images/resilience.svg, recovery, backup and CPS 230 across AWS, Azure and Google Cloud.

usage: python3 scripts/diagrams/resilience.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/resilience.svg
Icons are the official vendor icons in icons/ (AWS, Azure and Google Cloud icon sets); fonts are Geist (SIL OFL 1.1).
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

# ---- the diagram ----
P['bell']='<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.9 1.9 0 0 0 3.4 0"/>'
P['lock']='<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>'
P['search']='<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>'
P['key']='<circle cx="7.5" cy="15.5" r="4.5"/><path d="m10.7 12.3 9.3-9.3M17 6l3 3M14 9l2 2"/>'
P['users']='<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0"/><circle cx="17" cy="9" r="2.5"/><path d="M16 14.2a5 5 0 0 1 6 4.8"/>'
P['iso']='<rect x="3" y="3" width="18" height="18" rx="2" stroke-dasharray="3 2.5"/><rect x="8" y="8" width="8" height="8" rx="1"/>'
P['swap']='<path d="M4 8h14l-3-3M20 16H6l3 3"/>'
P['pulse']='<path d="M2 12h4l3-8 4 16 3-8h6"/>'
P['flag']='<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>'
P['doc']='<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/><path d="M8 13h8M8 17h5"/>'
P['server']='<rect x="3" y="3" width="18" height="7" rx="1.5"/><rect x="3" y="14" width="18" height="7" rx="1.5"/><path d="M7 6.5h.01M7 17.5h.01"/>'
BOR='#BFCAC6'; SUB='#3F4A47'; TINT='#EEF5F5'; TBOR='#B9D6D8'; LANE='#ECF0EE'
AMB_F='#FBF1E1'; AMB_S='#E2B66C'; AMB_T='#7A5410'
W=1800; M=40; SW=2.4
def line(x1,y1,x2,y2,dash=None,head=True,sw=SW,c=TEAL,start=False):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    mk=(' marker-end="url(#ah)"' if head else '')+(' marker-start="url(#ahs)"' if start else '')
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"{ds}{mk}/>')
def pth(d,dash=None,sw=SW):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<path d="{d}" fill="none" stroke="{TEAL}" stroke-width="{sw}" stroke-linejoin="round"{ds} marker-end="url(#ah)"/>')
def circ(x,y,n,r=15):
    o.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{TEAL}"/>'); text(x,y+5.5,n,15,600,'#fff','middle')
def shield(x,y,s=18,c=TEAL):
    sc=s/24; o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="{TINT}" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4" fill="none"/></g>')
def control(x,y,w,label):
    rect(x,y,w,32,TINT,TEAL,16,None,1.6); shield(x+9,y+6,20); text(x+36,y+21,label,14,600,TEAL)
def alert(x,y,w,label):
    rect(x,y,w,32,AMB_F,AMB_S,16,None,1.2)
    o.append(f'<g transform="translate({x+11},{y+7}) scale(.75)" fill="none" stroke="{AMB_T}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{P["bell"]}</g>')
    text(x+36,y+21,label,14,600,AMB_T)
def tag(x,y,s,right=True):
    w=len(s)*8.5+22; x=x-w if right else x
    rect(x,y,w,26,TINT,TBOR,13); text(x+w/2,y+18,s,14,400,TEAL,'middle',mono=True); return w
def row(x,y,kind,h,a,b):
    if kind=='i': img(h,x,y+2,28)
    elif kind=='i2':
        img(h[0],x-6,y-2,24); img(h[1],x+10,y+12,24)
    else: nic(h,x+2,y+4,24)
    text(x+42,y+16,a,16,600); text(x+42,y+37,b,14,500,SUB)
def lanecard(y,h,n,t,sub,ptr=None,pill=None):
    rect(M,y,W-2*M,h,LANE,LANE,10)
    rect(M+10,y+10,LW-10,h-20,TINT,TBOR,8)
    circ(M+41,y+41,n)
    tl=[t] if isinstance(t,str) else t
    for j,l in enumerate(tl): text(M+26,y+92+j*28,l,24,700)
    for j,l in enumerate(sub): text(M+26,y+120+(len(tl)-1)*28+j*20,l,14,500,SUB)
    ny=y+120+(len(tl)-1)*28+len(sub)*20+10
    for j,l in enumerate(ptr or []): text(M+26,ny+j*20,l,14,600,TEAL)
    if pill: (alert if pill[0]=='a' else control)(M+18,y+h-60,LW-26,pill[1])

# header and legend
text(M,70,'Multi-cloud landing zones: resilience',38,700)
text(M,104,'How each tier recovers from the primary to the recovery region, how backups survive ransomware, and how recovery tests demonstrate performance against CPS 230 tolerance levels.',18,500,SUB)
lx=1120; ly=50
line(lx,ly+16,lx+46,ly+16); text(lx+56,ly+21,'Replicate, fail over',14,500,SUB)
line(lx+212,ly+16,lx+258,ly+16,dash='7 5'); text(lx+268,ly+21,'Backup copy',14,500,SUB)
control(lx+378,ly,112,'Control')
alert(lx+504,ly,136,'Disruption')

LW=172; X0=M+LW+12; GAP=24; CW=(W-M-14-X0-2*GAP)/3
def colx(c): return X0+c*(CW+GAP)

# 1 Recovery tiers
y=132; H1=300
lanecard(y,H1,'1','Tiers',['Bank-defined','targets, not','CPS 230','thresholds'])
TI=[('Critical','critical','Active-active in Sydney and Melbourne','Multi-zone deployment where supported','15 min','5 min','Continuous replication, hourly backups, monthly kept 7 years','DR test twice a year'),
    ('Important','important','Warm standby in Melbourne','Multi-zone where supported, scaled up to fail over','4 h','1 h','Replication, daily backups kept 1 year, monthly 7 years','DR test every year'),
    ('Standard','standard','Restore from immutable backups','Rebuilt in Melbourne from the central copy','24 h','24 h','Daily backups, central copy kept 90 days','DR test every year')]
for c,(t,tg,a,b,rto,rpo,bk,dr) in enumerate(TI):
    x=colx(c); cy=y+14; ch=H1-28
    rect(x,cy,CW,ch,'#fff',TEAL if c==0 else BOR,8,None,2 if c==0 else 1.3)
    text(x+18,cy+36,t,20,700); tag(x+CW-14,cy+16,'criticality: '+tg)
    text(x+18,cy+66,a,16,600); text(x+18,cy+88,b,14,500,SUB)
    for k,(lab,v) in enumerate([('RTO',rto),('RPO',rpo)]):
        bx=x+18+k*((CW-48)/2+12); bw=(CW-48)/2
        rect(bx,cy+104,bw,62,TINT,TBOR,8)
        text(bx+14,cy+128,lab,14,400,TEAL,mono=True); text(bx+14,cy+156,v,24,700,INK)
        text(bx+bw-14,cy+128,'recover within' if k==0 else 'lose at most',14,500,SUB,'end')
    o.append(f'<line x1="{x+18}" y1="{cy+184}" x2="{x+CW-18}" y2="{cy+184}" stroke="{RULE}"/>')
    nic('archive',x+18,cy+196,22); text(x+50,cy+213,bk,14,500)
    nic('flag',x+18,cy+226,22); text(x+50,cy+243,dr,14,500)
    if c==0:
        pass

# 2-3 cloud columns
yH=y+H1+14; y2=yH+64; H2=256; H3=226
yc=y2
hy=y2+14
lanecard(y2,H2,'2',['Fail over'],['Primary and','recovery regions'],['→ network image','for routing'],('a','Region lost'))
y3=y2+H2+14
lanecard(y3,H3+58,'3',['Back up'],['Immutable copies','in Melbourne'],None,('c','Locked vaults'))
CL=[('aws','AWS','ap-southeast-2','ap-southeast-4','#FFF6E8','#EDC27E'),('azure','Azure','Australia East','Australia Southeast','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','australia-southeast1','australia-southeast2','#EEF7F0','#A9D6B6')]
FO=[[('i','aws-arc','Traffic switch','ARC Region switch plan, started by the team'),
     ('i2',('aws-aurora','aws-dynamodb'),'Data replication','Aurora global database, DynamoDB global tables'),
     ('i','aws-resilience-hub','Readiness checks','Resilience Hub checks each app against its tier')],
    [('i','azure-front-door','Traffic switch','Front Door routes traffic to healthy recovery origins'),
     ('i2',('azure-cosmos-db','azure-sql'),'Data replication','Cosmos DB and Azure SQL failover groups'),
     ('n','pulse','Readiness checks','Resiliency in Azure: apps, backups and recovery')],
    [('i','gcp-load-balancing','Traffic switch','Application Load Balancer routes traffic to recovery backends'),
     ('i2',('gcp-cloud-sql','gcp-spanner'),'Data replication','Cloud SQL replica promotion and Spanner regional resilience'),
     ('n','pulse','Readiness checks','Backup and DR shows each workload\'s protection')]]
BK=[[('i','aws-backup','Backup policy','AWS Backup organisation policy, applied by tag'),
     ('n','lock','Immutable backups','Copied to a recovery-region vault where supported'),
     ('n','iso','Tamper protection','Logically air-gapped vault, multi-party approval')],
    [('i','azure-backup','Backup policy','Azure Backup, applied by Azure Policy per tier'),
     ('i','azure-recovery-vault','Locked vault','Immutable backups with cross-region recovery where supported'),
     ('n','users','Tamper protection','Multi-user authorisation with Resource Guard')],
    [('i','gcp-generic','Backup policy','Backup and DR plans, applied by label per tier'),
     ('n','lock','Locked vault','Backup vault in Melbourne, enforced retention'),
     ('n','iso','Restricted vault access','Enforced retention and project deletion protection')]]
PB=['Vault Lock: no early deletes, root included','Locked immutability: no early deletes','Enforced retention, locked from its start date']
for c,(lg,n,r1,r2,cf,cs) in enumerate(CL):
    x=colx(c)
    # failover card with region strip
    cy=y2+14; ch=H2-28
    rect(x,yH,CW,52,cf,cs,8,None,1.6); img(lg,x+16,yH+8,36); text(x+62,yH+34,n,22,700)
    rect(x,cy,CW,ch,cf,cs,8,None,1.6)
    rw=(CW-32-56)/2
    for k,(lab,rg) in enumerate([('Primary: Sydney',r1),('Recovery: Melbourne',r2)]):
        bx=x+16+k*(rw+56)
        rect(bx,cy+14,rw,50,'#fff',TEAL if k else BOR,8,None,1.6 if k else 1.2)
        text(bx+12,cy+36,lab,16,700); text(bx+12,cy+55,rg,14,400,SUB,mono=True)
    line(x+16+rw+6,cy+39,x+16+rw+50,cy+39)
    for j,(k,ic,a,b) in enumerate(FO[c]): row(x+18,cy+80+j*48,k,ic,a,b)
    # backup card
    cy=y3+14; ch=H3-28
    rect(x,cy,CW,ch,cf,cs,8,None,1.6)
    for j,(k,ic,a,b) in enumerate(BK[c]): row(x+18,cy+16+j*58,k,ic,a,b)
    # local to central copy, dashed, in the gutter of rows 1 to 2
    line(x+32,cy+50,x+32,cy+72,dash='7 5')
# shared strip under the backup cards
sy=y3+H3-6; sw_=W-M-14-X0
rect(X0,sy,sw_,48,'#fff',TBOR,8,None,1.3)
nic('server',X0+16,sy+12,24); text(X0+52,sy+30,'Cross-cloud backup',16,700); text(X0+218,sy+30,'Commvault: one immutable copy for servers and databases, clouds and on-premises',14,500,SUB)
nic('key',X0+sw_/2+130,sy+12,24); text(X0+sw_/2+166,sy+30,'Backup keys',16,700); text(X0+sw_/2+278,sy+30,'Keys usable in Melbourne, multi-region where supported',14,500,SUB)

# 4 Recover clean
y4=y3+H3+58+14; H4=262
lanecard(y4,H4,'4',['Recover','clean'],['After ransomware','or a destructive','event'],['→ logging image','for triage'])
ST=[('Isolate','n','swap',['Stop the damage spreading','Contain the affected account','Restore into an isolated,','trusted recovery environment']),
    ('Restore','n','iso',['Into a clean recovery account,','subscription or project in Melbourne','From the immutable copy']),
    ('Scan','n','search',['Malware and integrity checks','Restore point verified to','predate compromise']),
    ('Cut over','n','check',['Traffic moves only once clean','Actual recovery time and data loss','measured against RTO and RPO,','recorded as evidence'])]
sw4=(W-M-14-X0-3*40)/4
for i,(t,k,ic,ls) in enumerate(ST):
    x=X0+i*(sw4+40); cy=y4+14; ch=H4-28
    rect(x,cy,sw4,ch,'#fff',TEAL if i==1 else BOR,8,None,2 if i==1 else 1.3)
    nic(ic,x+16,cy+14,26); text(x+52,cy+35,t,20,700)
    o.append(f'<line x1="{x+16}" y1="{cy+54}" x2="{x+sw4-16}" y2="{cy+54}" stroke="{RULE}"/>')
    for j,l in enumerate(ls): text(x+18,cy+84+j*26,l,16 if j==0 else 14,600 if j==0 else 500,INK if j==0 else SUB)
    if i==1:
        for q,h in enumerate(['aws','azure','google-cloud']): img(h,x+18+q*44,cy+ch-44,30)
    if i==0: alert(x+12,cy+ch-44,sw4-24,'Ransomware detected')
    if i<3: line(x+sw4+4,cy+ch/2,x+sw4+34,cy+ch/2)

# 5 Prove: APRA CPS 230
y5=y4+H4+14; H5=290
lanecard(y5,H5,'5',['Prove'],['APRA CPS 230,','July 2026','compilation'])
CP=[('para 35(a)','Critical operations',['Payments, deposits, custody,','settlement and clearing','run on the critical tier']),
    ('para 37','Tolerance levels',['Maximum disruption, data loss','and minimum service levels','during disruption, set per','critical operation']),
    ('para 42','Testing program',['Every critical operation,','annual BCP exercise, severe','but plausible scenarios']),
    ('para 43','Provider disruption',['Tests include losing a cloud','region or service, and the','cloud as a provider']),
    ('para 40','Notify APRA',['As soon as possible and','within 24 hours of a critical','operation disruption','outside tolerance'])]
sw5=(W-M-14-X0-4*16)/5
for i,(p,t,ls) in enumerate(CP):
    x=X0+i*(sw5+16); cy=y5+14; ch=H5-28
    rect(x,cy,sw5,ch,'#fff',BOR,8,None,1.3)
    tag(x+16,cy+16,p,right=False)
    text(x+16,cy+76,t,18,700)
    for j,l in enumerate(ls): text(x+16,cy+106+j*22,l,14 if False else 16,500,INK if j==0 else SUB)
    pill=[('c','No critical app in one region'),('c',['Tier RTO and RPO within','operational tolerances']),('c',['Measured against operational','tolerance levels']),('c','Clouds on the provider register'),('a','Outside tolerance: 24 hours')][i]
    if isinstance(pill[1],list):
        rect(x+12,cy+ch-60,sw5-24,50,TINT,TEAL,16,None,1.6); shield(x+21,cy+ch-45,20)
        for j,l in enumerate(pill[1]): text(x+48,cy+ch-39+j*19,l,14,600,TEAL)
    else: (control if pill[0]=='c' else alert)(x+12,cy+ch-44,sw5-24,pill[1])

H=y5+H5+52
text(W-M,H-18,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: resilience','Resilience in AWS, Azure and Google Cloud, side by side. 1 Tiers: bank-defined targets: critical runs active-active in Sydney and Melbourne with a 15 minute RTO and 5 minute RPO; important runs warm standby in Melbourne with 4 hours and 1 hour; standard restores from immutable backups with 24 hours and 24 hours. 2 Fail over from Sydney to Melbourne: ARC Region switch, Aurora and DynamoDB global data, and Resilience Hub on AWS; Front Door, Cosmos DB and SQL failover groups, and Resiliency in Azure; the Application Load Balancer, Cloud SQL and Spanner replicas, and the Backup and DR console on Google Cloud. 3 Back up: backup policies by tag or label, locked central vaults copied to Melbourne, a logically air-gapped vault with multi-party approval on AWS, multi-user authorisation on Azure, and restricted vault access with enforced retention on Google Cloud, plus Commvault and keys usable in Melbourne. 4 Recover clean after ransomware: isolate, restore into a clean recovery environment in Melbourne, scan, then cut over. 5 Prove against APRA CPS 230: critical operations, tolerance levels, the testing program, service provider disruption, and notifying APRA within 24 hours.')
svg=svg.replace('markerWidth="17" markerHeight="17"','markerWidth="12" markerHeight="12"',1)
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
pathlib.Path(sys.argv[1] if len(sys.argv)>1 else HERE.parents[1]/'docs/images/resilience.svg').write_text(svg)
