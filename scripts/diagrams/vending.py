#!/usr/bin/env python3
"""Draws docs/images/vending.svg, the multi-cloud account vending workflow.

usage: python3 scripts/diagrams/vending.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/vending.svg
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
BOR='#BFCAC6'; AMB_F='#FBF1E1'; AMB_S='#E2B66C'; AMB_T='#7A5410'; SUB='#3F4A47'; TINT='#EEF5F5'
W=1800; M=40; SW=2.4
def arrowT(x1,y1,x2,y2,dash=None):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{TEAL}" stroke-width="{SW}"{ds} marker-end="url(#ah)"/>')
def rp(pts,r=10):
    d=f'M{pts[0][0]} {pts[0][1]}'
    for i in range(1,len(pts)-1):
        (x0,y0),(x1,y1),(x2,y2)=pts[i-1],pts[i],pts[i+1]
        def toward(a,b,k):
            dx=b[0]-a[0]; dy=b[1]-a[1]; L=max(abs(dx),abs(dy)) or 1; k=min(k,L/2); return (a[0]+dx/L*k,a[1]+dy/L*k)
        p1=toward((x1,y1),(x0,y0),r); p2=toward((x1,y1),(x2,y2),r)
        d+=f' L{p1[0]} {p1[1]} Q{x1} {y1} {p2[0]} {p2[1]}'
    return d+f' L{pts[-1][0]} {pts[-1][1]}'
def pathT(d,dash=None,c=TEAL,sw=SW):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linejoin="round"{ds} marker-end="url(#ah)"/>')
def circ(x,y,n):
    o.append(f'<circle cx="{x}" cy="{y}" r="15" fill="{TEAL}"/>'); text(x,y+5.5,n,15,600,'#fff','middle')
def shield(x,y,s=18,c=TEAL):
    sc=s/24; o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="{TINT}" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4" fill="none"/></g>')
def gate(x,y,w,label):
    rect(x,y,w,32,TINT,TEAL,16,None,1.6); shield(x+9,y+6,20); text(x+36,y+21,label,14,600,TEAL)
def fail(x,y,w,label):
    rect(x,y,w,32,AMB_F,AMB_S,16,None,1.2)
    o.append(f'<g transform="translate({x+10},{y+7}) scale(.75)" fill="none" stroke="{AMB_T}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3 2 21h20z"/><path d="M12 10v5M12 18h.01"/></g>')
    text(x+36,y+21,label,14,500,AMB_T)
# header
text(M,70,'Multi-cloud landing zones: account vending',38,700)
lx=1080; ly0=50
gate(lx,ly0,170,'Approval gate')
fail(lx+184,ly0,160,'Failure path')
o.append(f'<line x1="{lx+362}" y1="{ly0+16}" x2="{lx+412}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="2.4" marker-end="url(#ah)"/>'); text(lx+420,ly0+21,'Main flow',14,500,SUB)
o.append(f'<line x1="{lx+508}" y1="{ly0+16}" x2="{lx+558}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="2.4" stroke-dasharray="7 5" marker-end="url(#ah)"/>'); text(lx+566,ly0+21,'Alternate route',14,500,SUB)
text(M,104,'From a ServiceNow request to a governed cloud environment on AWS, Azure or Google Cloud.',18,500,SUB)

LW=184; X0=M+LW+12; GAP=18; CW=(W-M-X0-6*GAP)/7
# columns 3 and 4 are wider so 'Validate and place' and 'Review and merge' fit at 18px
CWS=[CW,CW-8,CW-12,CW+24,CW+24,CW-10,CW-18]
def cw(c): return CWS[c]
def colx(c): return X0+sum(CWS[:c])+c*GAP
SN,GH,CL=132,436,760; LH={SN:288,GH:308,CL:336}
lanes=[(SN,'ServiceNow',['Request, approve','authorise, close'],['servicenow']),(GH,'GitHub',['Engineering','control plane'],['github']),(CL,'Cloud',['One governed','environment'],['aws','azure','google-cloud'])]
for ly,n,sub,ics in lanes:
    rect(M,ly,W-2*M,LH[ly],'#ECF0EE','#ECF0EE',10)
    rect(M+10,ly+10,LW-10,LH[ly]-20,TINT,'#B9D6D8',8)
    if len(ics)==1: img(ics[0],M+26,ly+26,48)
    else:
        for k,h in enumerate(ics): img(h,M+24+k*44,ly+30,36)
    text(M+26,ly+106,n,24,700)
    for j,l in enumerate(sub): text(M+26,ly+134+j*22,l,16,500,SUB)
CH=260
def card(c,ly,n,title,lines=(),pills=(),hl=False,x=None,w=None,h=CH,dash=None,ts=18):
    x=colx(c) if x is None else x; w=w or cw(c); y=ly+14
    rect(x,y,w,h,'#fff',TEAL if hl else BOR,8,dash,2 if hl else 1.3)
    if n: circ(x+28,y+30,n); tx=x+52
    else: tx=x+16
    text(tx,y+36,title,ts,700)
    o.append(f'<line x1="{x+16}" y1="{y+56}" x2="{x+w-16}" y2="{y+56}" stroke="{RULE}"/>')
    for j,l in enumerate(lines): text(x+16,y+84+j*24,l,16,500,INK)
    for k,(kind,lab) in enumerate(pills):
        py=y+h-46-(len(pills)-1-k)*40
        (gate if kind=='g' else fail)(x+12,py,w-24,lab)
    return x,y
def row(x,y,kind,h,a,b,acol=INK):
    if kind=='i': img(h,x,y+2,26)
    elif kind=='n': nic(h,x+1,y+3,24)
    elif kind=='s': shield(x,y+2,26)
    text(x+36,y+15,a,16,600,acol); text(x+36,y+35,b,14,500,SUB)
mid=lambda ly: ly+14+CH/2
# ServiceNow
card(0,SN,'1','Submit request',['Request a new cloud','environment','App code from CMDB','Workload, environments','Budget per environment'])
card(1,SN,'2','Approve',['App owner approves.','Security and risk join','when the data class','or criticality needs it'],[('g','Business approval'),('f','Rejected: no PR')])
# change record wide across cols 4-5
crx=colx(4); crw=cw(4)+cw(5)+GAP
x,y=card(None,SN,'','Change record',x=crx,w=crw)
o[-1]=o[-1]  # noop
rect(crx+crw-216,y+15,200,28,TINT,'#B9D6D8',14); text(crx+crw-116,y+34,'Before every prod apply',14,600,TEAL,'middle')
for j,l in enumerate(['A change record is raised from the plan, linked to','the pull request and the ticket.']): text(crx+16,y+84+j*24,l,16,500)
o.append(f'<text x="{crx+16}" y="{y+150}" font-family="Geist,system-ui,-apple-system,\'Segoe UI\',sans-serif" font-size="14" font-weight="600" fill="{INK}">Plan → Raised → Authorised → <tspan fill="{TEAL}">Prod approval → Apply</tspan></text>')
gate(crx+12,y+CH-46,crw-24,'Change authorised')
xs,ys=card(2,SN,'','GitHub integration',['A GitHub App that','ServiceNow uses, on','this repo only. Opens','PRs, never merges'])
xa,ya=card(3,SN,'','One audit trail',['The ticket holds the','PR, placement, plan,','change and result.','The PR is the','engineering record'])
nic('book',xa+cw(3)-42,ya+16,24)
card(6,SN,'8','Close request',['Cloud ID, team repo','and access group','recorded. Closes once','deployed and verified'],[('f','Not verified: open')])
# GitHub
dx=colx(0); dw=cw(0)+cw(1)+GAP; dh=178
rect(dx,GH+14,dw,dh,'#fff',BOR,8,'7 5',1.3)
img('github',dx+16,GH+28,26); text(dx+52,GH+48,'Direct GitHub request',18,700)
o.append(f'<line x1="{dx+16}" y1="{GH+68}" x2="{dx+dw-16}" y2="{GH+68}" stroke="{RULE}"/>')
for j,l in enumerate(['Engineers and migration waves raise the request','file as a pull request. It still needs a ServiceNow','ticket and the step 2 approvals, with security','and risk where needed, then the same gates.']): text(dx+16,GH+94+j*24,l,16,500)
card(2,GH,'3','Pull request',['A request/<ticket>','branch adds the file','in requests/teams/.','PR linked to ticket'])
x,y=card(3,GH,'4','Validate and place',[],[('f','Fails: merge blocked')])
row(x+16,y+68,'n','spec','Schema','request.v1.json')
row(x+16,y+114,'i','opa','OPA placement','Recommends a cloud')
row(x+16,y+160,'i','terraform','Plan checks','OPA, Checkov, cost')
card(4,GH,'5','Review and merge',['Platform team checks','the cloud and tenant','folders, then merges','to protected main.'],[('g','Platform approval')])
x6,y6=card(5,GH,'6','Provision',[],hl=True)
row(x6+16,y6+68,'i','terraform','Plan','Terraform, per folder')
row(x6+16,y6+122,'s',None,'Prod approval','After change',TEAL); text(x6+52,y6+175,'authorisation',14,500,SUB)
row(x6+16,y6+186,'i','github-actions','Apply','Apply approved plan'); text(x6+52,y6+239,'using OIDC',14,500,SUB)
for k in range(2):
    yy=y6+102+k*60; o.append(f'<line x1="{x6+29}" y1="{yy}" x2="{x6+29}" y2="{yy+18}" stroke="{RULE}" stroke-width="2"/>')
# verify card col6
card(6,GH,'7','Hand over',['Verify deployment,','guardrails and access.','Result posted to','the ticket'])
# arrows
arrowT(colx(0)+cw(0)+3,mid(SN),colx(1)-6,mid(SN))
arrowT(colx(1)+cw(1)+3,mid(SN),colx(2)-6,mid(SN))
ax2=colx(2)+cw(2)/2
arrowT(ax2,SN+14+CH+2,ax2,GH+14-6)
for c in (2,3,4): arrowT(colx(c)+cw(c)+3,mid(GH),colx(c+1)-6,mid(GH))
# plan -> change record -> production approval
px=x6+cw(5)-30
pathT(f'M{x6+cw(5)*0.35} {y6} V{SN+14+CH+6}')
text(x6+cw(5)*0.35-8,SN+14+CH+26,'plan',14,600,TEAL,'end',mono=True)
pathT(f'M{x6+cw(5)*0.75} {SN+14+CH} V{y6-6}',dash='7 5'); text(x6+cw(5)*0.75+8,SN+14+CH+26,'authorised',14,600,TEAL,mono=True)
text(x6+cw(5)*0.85+8,y6-12,'',1)
# provision -> verify -> close
arrowT(x6+cw(5)+3,mid(GH),colx(6)-6,mid(GH))
arrowT(colx(6)+cw(6)/2,GH+14,colx(6)+cw(6)/2,SN+14+CH+6)
# down to cloud
ax=x6+cw(5)/2
arrowT(ax,GH+14+CH+2,ax,CL+14-6)
# direct route dashed
yb=GH+LH[GH]-12; jx=colx(3)-GAP/2
pathT(rp([(dx+dw/2,GH+14+dh+2),(dx+dw/2,yb),(jx,yb),(jx,mid(GH)+12)]),dash='7 5')
# clouds lane
ly=CL+14; ch2=LH[CL]-28
fx=colx(0); fw=cw(0)+cw(1)+GAP
rect(fx,ly,fw,ch2,'#fff',BOR,8,None,1.3)
text(fx+16,ly+34,'Landing zone foundation',18,700)
rect(fx+fw-118,ly+16,102,26,TINT,'#B9D6D8',13); text(fx+fw-67,ly+34,'Built first',14,600,TEAL,'middle')
o.append(f'<line x1="{fx+16}" y1="{ly+56}" x2="{fx+fw-16}" y2="{ly+56}" stroke="{RULE}"/>')
text(fx+16,ly+82,'All seven platform layers, 00 to 60, are built',16,500); text(fx+16,ly+106,'before any tenant is vended.',16,500)
lay=[('entra-id','i','Identity and access','identity image'),('decision','n','Network','network image'),('archive','n','Logging and detection','logging image'),('shield','n','Guardrails, policy and tags','overview image')]
for k,(h,kind,t,ptr) in enumerate(lay):
    cy=ly+128+k*32
    if kind=='i': img(h,fx+16,cy,22)
    else: nic(h,fx+16,cy,22)
    text(fx+48,cy+17,t,16,500); text(fx+fw-16,cy+17,'→ '+ptr,14,600,TEAL,'end')
text(fx+16,ly+ch2-22,'Tenants read its outputs and never change it.',14,500,SUB)
arrowT(fx+fw+3,ly+ch2/2,colx(2)-6,ly+ch2/2)
gx=colx(2); gw=W-M-14-gx
rect(gx,ly,gw,ch2,'#fff',TEAL,8,None,2)
text(gx+16,ly+34,'Governed cloud environment',18,700); text(gx+296,ly+34,'one of three, in the cloud the platform team confirmed',16,500,SUB)
o.append(f'<line x1="{gx+16}" y1="{ly+56}" x2="{gx+gw-16}" y2="{ly+56}" stroke="{RULE}"/>')
cc=[('aws','aws-account','AWS account',['In the Workloads OU,','under Control Tower','Deploy role'],'#FFF6E8','#EDC27E'),
    ('azure','azure-subscription','Azure subscription',['In Corp or Online,','on the Virtual WAN hub','Managed identity'],'#EDF4FC','#A4C6EA'),
    ('google-cloud','gcp-project','Google Cloud project',['In its environment','folder, on Shared VPC','Service account'],'#EEF7F0','#A9D6B6')]
tw=318; og=34; bw=(gw-32-2*og-tw-18)/3
for k,(lg,ic,t,ls,fill,st) in enumerate(cc):
    bx=gx+16+k*(bw+og); by=ly+72; bh=ch2-124
    rect(bx,by,bw,bh,fill,st,8,None,1.4)
    img(lg,bx+16,by+16,34); img(ic,bx+bw-58,by+14,40)
    text(bx+16,by+86,t,18,600)
    for j,l in enumerate(ls): text(bx+16,by+114+j*23+(10 if j>1 else 0),l,16,500 if j<2 else 600,SUB if j<2 else INK)
    if k<2: text(bx+bw+og/2,by+bh/2+5,'or',14,600,SUB,'middle')
shield(gx+16,ly+ch2-42,22); text(gx+46,ly+ch2-25,'Each deploy identity: OIDC trust scoped to the approved repo and deployment context',16,500)
ex=gx+16+3*bw+2*og+18; ew=gx+gw-16-ex
rect(ex,ly+72,ew,ch2-88,TINT,'#B9D6D8',8)
text(ex+16,ly+100,'Delivered to the team',18,600,TEAL)
ev=[('github','i','Team repo, keyless deploy'),('entra-id','i','Read-only console access'),('gate','n','Infrastructure changes via pipeline'),('shield','n','14 guardrails, seven tags'),('decision','n','Private network, if asked'),('tag','n','Budgets and cost alerts')]
for j,(h,kind,t) in enumerate(ev):
    yy=ly+112+j*27
    if kind=='i': img(h,ex+16,yy,20)
    else: nic(h,ex+16,yy,20)
    text(ex+42,yy+15,t,16,500)
H=CL+LH[CL]+48
text(W-M,H-16,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: account vending','Multi-cloud account vending. ServiceNow: submit, business approval, change record authorised before every production apply, and close. GitHub: a pull request opened by the ServiceNow GitHub integration or directly, validate and place with the schema, OPA placement and plan checks, platform approval and merge, then provision: plan, production approval and apply over OIDC, then verify and hand over. Cloud: one AWS account, Azure subscription or Google Cloud project on the landing zone foundation.')
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
pathlib.Path(sys.argv[1] if len(sys.argv)>1 else HERE.parents[1]/'docs/images/vending.svg').write_text(svg)
