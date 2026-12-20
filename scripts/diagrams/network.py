#!/usr/bin/env python3
"""Draws docs/images/network.svg, the network in AWS, Azure and Google Cloud side by side.

usage: python3 scripts/diagrams/network.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/network.svg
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
'users':'<circle cx="9" cy="8" r="4"/><path d="M2 21v-1a6 6 0 0 1 6-6h2a6 6 0 0 1 6 6v1"/><path d="M16 4a4 4 0 0 1 0 8M22 21v-1a6 6 0 0 0-4-5.6"/>',
'globe':'<circle cx="12" cy="12" r="10"/><path d="M2 12h20M12 2a15 15 0 0 1 0 20M12 2a15 15 0 0 0 0 20"/>',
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
_text=text
def text(x,y,s_,size=14,w=400,fill=INK,anchor='start',mono=False,ls=None):
    # the set's type scale: nothing under 14, body 16 (scripts/diagrams/README.md, Style)
    size=14 if size<15 else 16 if size<16 else size
    _text(x,y,s_,size,w,fill,anchor,mono,ls)
def chip(x,y,s_,w=None,fill='#fff',stroke=RULE,col=INK,mono=True,size=14):
    w=w or (len(s_)*8.6+18)
    rect(x,y,w,26,fill,stroke,13); text(x+w/2,y+18,s_,size,400,col,'middle',mono=mono); return w
def tag(x,y,s_,anchor='middle',mono=True,size=14,fill='#fff'):
    w=len(s_)*(8.6 if mono else 7.8)+20; x0=x-w/2 if anchor=='middle' else x
    rect(x0,y,w,26,fill,TBOR,13); text(x0+w/2,y+18,s_,size,600,TEAL,'middle',mono=mono); return w
def ctext(x,y,s,size=15,w=500,fill=INK):
    for j,l in enumerate(s.split('\n')): text(x,y+j*(size+3),l,size,w,fill,'middle')
def bidir(x1,y,x2):
    o.append(f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" stroke="{TEAL}" stroke-width="2.4" marker-start="url(#ahs)" marker-end="url(#ah)"/>')
EG=INK
def rp(pts,r=10):
    d=f'M{pts[0][0]} {pts[0][1]}'
    for i in range(1,len(pts)-1):
        (x0,y0),(x1,y1),(x2,y2)=pts[i-1],pts[i],pts[i+1]
        def toward(a,b,k):
            dx=b[0]-a[0]; dy=b[1]-a[1]; L=max(abs(dx),abs(dy)) or 1; k=min(k,L/2); return (a[0]+dx/L*k,a[1]+dy/L*k)
        p1=toward((x1,y1),(x0,y0),r); p2=toward((x1,y1),(x2,y2),r)
        d+=f' L{p1[0]} {p1[1]} Q{x1} {y1} {p2[0]} {p2[1]}'
    return d+f' L{pts[-1][0]} {pts[-1][1]}'
def seg(d,c=TEAL,dash=None,both=False,head=True,sw=2.4):
    if isinstance(d,list): d=rp(d)
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    k='k' if c!=TEAL else ''
    ms=f' marker-start="url(#ahs{k})"' if both else ''
    me=f' marker-end="url(#ah{k})"' if head else ''
    o.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"{ds}{ms}{me}/>')
def box(x,y,w,h,label,note=None,hl=False,items=(),isz=44):
    rect(x,y,w,h,'#fff',TEAL if hl else BOR,8,None,2.2 if hl else 1.2)
    text(x+14,y+24,label,12.5,600,TEAL if hl else SUB,mono=True,ls='0.5')
    if note: tag(x+w-12-(len(note)*8.6+20),y+8,note,anchor='start')
    n=len(items); cell=(w-16)/max(n,1)
    for k,(h_,t) in enumerate(items):
        mx=x+8+cell*k+cell/2; img(h_,mx-isz/2,y+38,isz); ctext(mx,y+38+isz+20,t,14.5 if cell>120 else 13)
def card(x,y,w,h,icon,title,lines,ic_img=True,fill='#fff',stroke=BOR):
    rect(x,y,w,h,fill,stroke,8,None,1.3)
    if ic_img: img(icon,x+16,y+15,30)
    else: nic(icon,x+16,y+16,26)
    text(x+56,y+37,title,18,700)
    for j,l in enumerate(lines): text(x+16,y+68+j*21,l,15,500,SUB)

text(M,70,'Multi-cloud landing zones: network',38,700)
text(M,104,'Private by default: each cloud has its own edge, hub and inspection, in Sydney and Melbourne with failover between them.',17,500,SUB)
lx=W-M-860; ly=78
leg=[('Ingress',TEAL,None,False),('Egress',EG,None,False),('Hybrid',TEAL,'7 5',True),('Between clouds',EG,'1 5',True)]
for lab,c,d,b in leg:
    seg(f'M{lx+(8 if b else 0)} {ly-5} H{lx+44}',c,d,b,sw=3 if d=='1 5' else 2.4); text(lx+56,ly,lab,15,500,SUB); lx+=56+len(lab)*8.4+28

LPW=252; RPW=272; X0=M+LPW+24; X1=W-M-RPW-24; G=24; colw=(X1-X0-2*G)/3
def cx(c): return X0+c*(colw+G)
half=(colw-12)/2

# users and the internet
yA=136; hA=64
rx=W-M-RPW
rect(M,yA,W-2*M,hA,'#fff',BOR,8,None,1.3); nic('users',M+16,yA+19,26); text(M+54,yA+30,'Users',18,700); text(M+54,yA+51,'Customers, partners, staff',14.5,500,SUB)
nic('globe',rx+16,yA+19,26); text(rx+54,yA+30,'Internet',18,700); text(rx+54,yA+51,'Approved destinations only',14.5,500,SUB)

# internet edge, per cloud: ingress and egress
yE=262; hE=112
ub=yA+hA/2-0; ib=yA+hA/2+16
def xin(c): return cx(c)+pad+(colw-2*pad-14)*0.22-12   # ingress lane, left of the egress lane
def xout(c): return xin(c)+24
pad=14
for c in range(3):
    seg(f'M{xin(c)} {yA+hA+2} V{yE-4}')
ing=[[('aws-waf','CloudFront\nand WAF')],[('azure-front-door','Front Door\nand WAF')],[('gcp-load-balancing','Load\nBalancer'),('gcp-cloud-armor','Cloud\nArmor')]]
egr=[[('aws-vpc','NAT gateway')],[('azure-virtual-wan','Secured hub')],[('gcp-cloud-nat','Cloud NAT')]]
for c in range(3):
    x=cx(c); box(x,yE,half,hE+18,'INGRESS',None,False,ing[c],39)
    box(x+half+12,yE,half,hE+18,'EGRESS',None,False,egr[c],39)
# egress up to the internet
for c in range(3):
    ex=cx(c)+colw-22; seg(f'M{ex} {yE-2} V{yA+hA+5}',EG)

# landing zone columns
yC=yE+hE+18+40; pad=14
yH=yC+92; hI=134; hHub=134; hB=140; vg=34
yHub=yH+hI+vg; yB=yHub+hHub+vg; yCend=yB+hB+pad
clouds=[('aws','AWS','#FFF6E8','#EDC27E'),('azure','Azure','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','#EEF7F0','#A9D6B6')]
for c,(h_,n,f,st) in enumerate(clouds):
    x=cx(c); rect(x+7,yC-7,colw,yCend-yC,f,st,8,None,1.2); rect(x,yC,colw,yCend-yC,f,st,8,None,1.6)
    tw=len(n)*12.6+44; sx=x+colw/2-tw/2
    img(h_,sx,yC+10,34); text(sx+44,yC+35,n,24,700)
    # chips sit between the ingress/egress lanes on the left and the egress riser on the right
    sx0=xout(c)+10; chip(sx0,yC+54,'Sydney',w=72,fill='#fff',stroke=TBOR,col=TEAL); chip(sx0+120,yC+54,'Melbourne',w=98,fill='#fff',stroke=TBOR,col=TEAL)
    o.append(f'<line x1="{sx0+77}" y1="{yC+67}" x2="{sx0+115}" y2="{yC+67}" stroke="{INK}" stroke-width="1.6" marker-start="url(#ahsi)" marker-end="url(#ahi)"/>')
# private origins: ingress down into the landing zone; inspection up to egress
for c in range(3):
    x=cx(c)
    seg(f'M{xin(c)} {yE+hE+20} V{yH-4}')
    seg(f'M{x+colw-22} {yH-2} V{yE+hE+22}',EG)
insp=[[('aws-network-firewall','Network Firewall')],[('azure-firewall','Azure Firewall,\nin the secured hub')],[('gcp-ngfw','Cloud NGFW\nEnterprise')]]
hub=[[('aws-cloud-wan','Cloud WAN')],[('azure-virtual-wan','Virtual WAN'),('azure-avnm','Network\nManager')],[('gcp-ncc','Network\nConnectivity Center'),('gcp-vpc','Shared VPCs')]]
hubn=['4 segments','routing intent','mesh']
team=[[('aws-vpc','Prod'),('aws-vpc','Nonprod')],[('azure-vnet','Prod'),('azure-vnet','Nonprod')],[('gcp-vpc','Prod'),('gcp-vpc','Nonprod')]]
hyb=[[('aws-direct-connect','Direct\nConnect'),('aws-vpn','VPN')],[('azure-expressroute','ExpressRoute\nDirect'),('azure-vpn','VPN')],[('gcp-interconnect','Interconnect'),('gcp-ha-vpn','HA VPN')]]
for c in range(3):
    x=cx(c)+pad; w=colw-2*pad
    box(x,yH,w,hI,'INSPECTION','or Palo Alto',True,insp[c])
    box(x,yHub,w,hHub,'HUB',hubn[c],False,hub[c])
    bw=(w-14)*0.44; hw=w-14-bw; hx=x+bw+14+hw/2
    box(x,yB,bw,hB,'WORKLOADS',None,False,team[c],39)
    box(x+bw+14,yB,hw,hB,'HYBRID LINK',None,False,hyb[c],39)
    seg(f'M{xin(c)} {yH+hI+2} V{yHub-4}'); seg(f'M{xin(c)} {yHub+hHub+2} V{yB-4}')
    seg(f'M{xout(c)} {yHub-2} V{yH+hI+5}',EG)
    seg(f'M{xout(c)} {yB-2} V{yHub+hHub+5}',EG)
    seg(f'M{hx} {yHub-5} V{yH+hI+5}',TEAL,'7 5',True)
    seg(f'M{hx} {yB-5} V{yHub+hHub+5}',TEAL,'7 5',True)

lanes=[(yE,hE+18,'1','Internet edge',['Controlled ingress','and egress, per cloud'],['WAF','DDoS','NAT']),
 (yH,hI,'2','Inspection',['All traffic in and out:','hybrid and cross-zone'],['IDS/IPS','TLS','URL']),
 (yHub,hHub,'3','Hub',['One per region: Sydney,','Melbourne, Singapore'],['segments']),
 (yB,hB,'4','Workloads',['Private spokes, built at','vending, one per environment'],['private'])]
for y,h,n,t,ls,chips in lanes:
    hl=(t=='Inspection')
    rect(M,y,LPW,h,TINT,TEAL if hl else TBOR,8,None,1.8 if hl else 1.2)
    circ(M+28,y+30,n,16); text(M+54,y+39,t,24,700,TEAL if hl else INK)
    for j,l in enumerate(ls): text(M+16,y+64+j*18,l,14,500,SUB)
    fx=M+16
    for ch in chips: fx+=chip(fx,y+h-36,ch,fill='#fff',stroke=TBOR,col=TEAL)+6

# bank data centres and the hybrid bus
yBus=yCend+44
yBk=yCend+6; hBk=146
card(M,yBk,LPW,hBk,'data-centre','Bank data centres',['10.0.0.0/12, 10.16.0.0/12,','172.16.0.0/12, kept as is.','MACsec on supported links.'])
d=f'M{M+LPW+2} {yBus}'
for c in range(2):
    xc=cx(c)+colw-7; d+=f' H{xc-8} A8 8 0 0 1 {xc+8} {yBus}'
d+=f' H{cx(2)+pad+(colw-2*pad-14)*0.72+14}'
seg(d,TEAL,'7 5',head=False)
for c in range(3):
    x=cx(c)+pad; bw=(colw-2*pad-14)*0.44; hw=colw-2*pad-14-bw; hx=x+bw+14+hw/2
    seg([(hx,yBus-4),(hx,yB+hB+4)],TEAL,'7 5',True)
o.append(f'<circle cx="{M+LPW+2}" cy="{yBus}" r="4" fill="{TEAL}"/>')

# private links between clouds
yX=yBus+30; hX=84
rect(X0,yX,X1-X0,hX,TINT,TBOR,8,None,1.3)
text(X0+16,yX+28,'BETWEEN CLOUDS',12.5,600,TEAL,mono=True,ls='0.5')
text(X0+16,yX+54,'Private links, inspected',15,500,SUB); text(X0+16,yX+73,'on both sides. IPsec backup',15,500,SUB)
pairs=[('aws','azure','AWS Interconnect - multicloud'),('azure','google-cloud','Cross-Cloud Interconnect'),('aws','google-cloud','AWS Interconnect - multicloud')]
for c in range(3):
    x=cx(c); seg([(x+colw-7,yX-4),(x+colw-7,yHub+hHub/2),(x+colw-pad+4,yHub+hHub/2)],EG,'1 5',True,sw=3)
pw=(X1-X0-230)/3
for k,(a,b2,t) in enumerate(pairs):
    bx=X0+222+k*pw; img(a,bx+pw/2-72,yX+14,30); seg(f'M{bx+pw/2-22} {yX+29} H{bx+pw/2+22}',EG,'1 5',True,sw=3); img(b2,bx+pw/2+40,yX+14,30)
    ctext(bx+pw/2,yX+68,t,14.5,500)

# right panel: address plan, trust zones, DNS
ry=yE; rh=310
rect(rx,ry,RPW,rh,'#fff',BOR,8,None,1.3); nic('ruler',rx+16,ry+16,26); text(rx+54,ry+37,'Address plan',18,700)
plan=[('/11','per cloud'),('/13','per region'),('/15','per environment'),('/22','per workload network')]
for j,(a,b) in enumerate(plan):
    yy=ry+62+j*34; chip(rx+16,yy,a,w=52,fill=TINT,stroke=TBOR,col=TEAL); text(rx+80,yy+17,b,15,500)
blocks=[('aws','10.64.0.0/11'),('azure','10.96.0.0/11'),('google-cloud','10.128.0.0/11')]
for j,(h_,b) in enumerate(blocks):
    yy=ry+214+j*22; img(h_,rx+16,yy-14,18); text(rx+44,yy,b,14,400,INK,mono=True)
text(rx+16,ry+rh-14,'Plans stop on any overlap.',15,500,SUB)
ry2=ry+rh+16; rh2=136
rect(rx,ry2,RPW,rh2,'#fff',BOR,8,None,1.3); nic('shield',rx+16,ry2+16,26); text(rx+54,ry2+37,'Trust zones',18,700)
for j,l in enumerate(['Prod, nonprod, shared, hybrid.','Prod and nonprod never talk','directly. Approved cross-zone','traffic requires inspection.']): text(rx+16,ry2+66+j*20,l,15,500,SUB if j else INK)
ry3=ry2+rh2+16; rh3=150
rect(rx,ry3,RPW,rh3,'#fff',BOR,8,None,1.3); nic('decision',rx+16,ry3+16,26); text(rx+54,ry3+37,'DNS',18,700)
dl=['One bank.internal namespace.','Resolvers forward between','clouds and on-premises, with','DNS filtering.']
for j,l in enumerate(dl): text(rx+16,ry3+66+j*20,l,15,500,SUB if j>1 else INK)
ry4=ry3+rh3+16; rh4=118
rect(rx,ry4,RPW,rh4,'#fff',BOR,8,None,1.3); nic('plug',rx+16,ry4+16,26); text(rx+54,ry4+37,'Private endpoints',18,700)
for j,l in enumerate(['Origins and cloud services','stay private. Public apps only','through WAF-protected edges.']): text(rx+16,ry4+66+j*20,l,15,500,SUB if j else INK)
ry5=ry4+rh4+16; rh5=yX+hX-ry5
rect(rx,ry5,RPW,rh5,'#fff',BOR,8,None,1.3); nic('clock',rx+16,ry5+16,26); text(rx+54,ry5+37,'Regions',18,700)
for j,l in enumerate(['Failover set up per workload.','Singapore holds no','Australian customer data.']): text(rx+16,ry5+66+j*20,l,15,500,SUB if j else INK)

H=yX+hX+64
text(W-M,H-20,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: network','Users reach each cloud through its own edge: CloudFront, Front Door or the global load balancer, each with a WAF, to private origins. Egress leaves through each cloud\'s inspection: AWS Network Firewall, Azure Firewall Premium or Cloud NGFW Enterprise, or Palo Alto. Each cloud has a hub per region (Cloud WAN, Virtual WAN, Network Connectivity Center), private workload networks of a /22, and hybrid links from the bank\'s data centres (Direct Connect, ExpressRoute Direct, Interconnect, with VPN backup). Private links join the clouds. Sydney and Melbourne run the same design with failover. One address plan, trust zones, one DNS namespace and private endpoints apply everywhere.')
mk=lambda i,rx_,c,o_: f'<marker id="{i}" viewBox="0 0 10 10" refX="{rx_}" refY="5" markerWidth="12" markerHeight="12" markerUnits="userSpaceOnUse" orient="{o_}"><path d="M0 0L10 5L0 10z" fill="{c}"/></marker>'
svg=svg.replace('</marker></defs>','</marker>'+mk('ahs',1,TEAL,'auto-start-reverse')+mk('ahk',9,EG,'auto')+mk('ahsk',1,EG,'auto-start-reverse')+mk('ahi',9,INK,'auto').replace('12" markerHeight="12','9" markerHeight="9')+mk('ahsi',1,INK,'auto-start-reverse').replace('12" markerHeight="12','9" markerHeight="9')+'</defs>',1)
svg=svg.replace("format('woff2');}</style>","format('woff2');}@font-face{font-family:'Geist';font-weight:500;src:url(data:font/woff2;base64,"+font('Geist-Medium.woff2')+") format('woff2');}@font-face{font-family:'Geist';font-weight:700;src:url(data:font/woff2;base64,"+font('Geist-Bold.woff2')+") format('woff2');}</style>",1)
out=sys.argv[1] if len(sys.argv)>1 else str(HERE.parents[1]/'docs/images/network.svg')
open(out,'w').write(svg)
