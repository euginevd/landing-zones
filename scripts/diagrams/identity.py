#!/usr/bin/env python3
"""Draws docs/images/identity.svg: how people, pipelines and break-glass get into AWS, Azure and Google Cloud.

usage: python3 scripts/diagrams/identity.py [out.svg], then scripts/diagrams/svg-for-github.py docs/images/identity.svg
Icons are the official vendor icons in icons/; fonts are Geist (SIL OFL 1.1). Same style as vending.py.
Facts come from platform/*/00-bootstrap, platform/*/20-identity, platform/shared/entra, modules/aws/break-glass,
the break-glass alerts in platform/aws/40-security and platform/{azure,gcp}/30-logging, and docs/standards/guardrails.md (GR-05, GR-09).
"""
import base64,html,pathlib,sys

HERE=pathlib.Path(__file__).resolve().parent
IC=str(HERE/'icons')+'/'; F=str(HERE/'fonts')+'/'
def icon(h): return 'data:image/svg+xml;base64,'+base64.b64encode(open(IC+h+'.svg','rb').read()).decode()
def font(n): return base64.b64encode(open(F+n,'rb').read()).decode()
INK='#111716'; MUTE='#5B6663'; RULE='#DDE3E0'; TEAL='#0B6B74'; PAPER='#F6F7F5'
BOR='#BFCAC6'; AMB_F='#FBF1E1'; AMB_S='#E2B66C'; AMB_T='#7A5410'; SUB='#3F4A47'; TINT='#EEF5F5'
o=[]
def e(s): return html.escape(s,quote=True)
def text(x,y,s,size=14,w=400,fill=INK,anchor='start',mono=False):
    fam="'Geist Mono',ui-monospace,monospace" if mono else "Geist,system-ui,-apple-system,'Segoe UI',sans-serif"
    o.append(f'<text x="{x}" y="{y}" font-family="{fam}" font-size="{size}" font-weight="{w}" fill="{fill}" text-anchor="{anchor}">{e(s)}</text>')
def rect(x,y,w,h,fill='#fff',stroke=RULE,r=8,dash=None,sw=1):
    d=f' stroke-dasharray="{dash}"' if dash else ''
    o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')
def img(h,x,y,s=28): o.append(f'<image x="{x}" y="{y}" width="{s}" height="{s}" href="{icon(h)}" preserveAspectRatio="xMidYMid meet"/>')
# neutral outline icons (24 grid), teal stroke
P={
'eye':'<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
'key':'<circle cx="7.5" cy="15.5" r="4.5"/><path d="m10.7 12.3 9.8-9.8M17 6l3 3M14.5 8.5l2.5 2.5"/>',
'check':'<path d="M9 11l3 3 8-8"/><path d="M20 12v6a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h9"/>',
'bot':'<rect x="4" y="8" width="16" height="12" rx="2"/><path d="M12 8V4M9 4h6M2 14h2M20 14h2"/><circle cx="9" cy="14" r="1"/><circle cx="15" cy="14" r="1"/>',
'lock':'<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
}
def nic(k,x,y,s=26,c=TEAL):
    sc=s/24
    o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">{P[k]}</g>')
SW=4.2
def pathT(d,dash=None,sw=SW,head=True):
    ds=f' stroke-dasharray="{dash}"' if dash else ''
    mk=' marker-end="url(#ah)"' if head else ''
    o.append(f'<path d="{d}" fill="none" stroke="{TEAL}" stroke-width="{sw}" stroke-linejoin="round"{ds}{mk}/>')
def circ(x,y,n):
    o.append(f'<circle cx="{x}" cy="{y}" r="15" fill="{TEAL}"/>'); text(x,y+5.5,n,15,600,'#fff','middle')
def shield(x,y,s=18,c=TEAL):
    sc=s/24; o.append(f'<g transform="translate({x},{y}) scale({sc})" fill="{TINT}" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2 4 5v6c0 5 3.4 9.3 8 11 4.6-1.7 8-6 8-11V5z"/><path d="m9 12 2 2 4-4" fill="none"/></g>')
def gate(x,y,w,label):
    ls=label.split('\n'); h=32+20*(len(ls)-1)
    rect(x,y,w,h,TINT,TEAL,16,None,1.6); shield(x+9,y+6,20)
    for j,l in enumerate(ls): text(x+36,y+21+j*20,l,14,600,TEAL)
def alert(x,y,w,label):
    rect(x,y,w,32,AMB_F,AMB_S,16,None,1.2)
    o.append(f'<g transform="translate({x+10},{y+7}) scale(.75)" fill="none" stroke="{AMB_T}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.9 1.9 0 0 0 3.4 0"/></g>')
    text(x+36,y+21,label,14,500,AMB_T)
def wrap(W,H,title,desc):
    fonts=''.join(f"@font-face{{font-family:'{fam}';font-weight:{wt};src:url(data:font/woff2;base64,{font(fn)}) format('woff2');}}" for fam,wt,fn in [('Geist',400,'Geist-Regular.woff2'),('Geist',500,'Geist-Medium.woff2'),('Geist',600,'Geist-SemiBold.woff2'),('Geist',700,'Geist-Bold.woff2'),('Geist Mono',400,'GeistMono-Regular.woff2')])
    return f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img">
<title>{e(title)}</title>
<desc>{e(desc)}</desc>
<defs><style>{fonts}</style><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="17" markerHeight="17" markerUnits="userSpaceOnUse" orient="auto"><path d="M0 0L10 5L0 10z" fill="{TEAL}"/></marker></defs>
<rect width="{W}" height="{H}" fill="{PAPER}"/>
{''.join(o)}
</svg>'''

# ---- the diagram ----
W=1800; M=40
text(M,70,'Multi-cloud landing zones: identity and access',38,700)
text(M,104,'Secure by design: phishing-resistant sign-in, no standing admin, keyless pipelines and an identity for every AI agent. No long-lived deployment credentials.',17,500,SUB)
lx=990; ly0=50
gate(lx,ly0,120,'Control')
alert(lx+134,ly0,150,'Alert on use')
o.append(f'<line x1="{lx+302}" y1="{ly0+16}" x2="{lx+352}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="4" marker-end="url(#ah)"/>'); text(lx+360,ly0+21,'Authentication and federation',14,500,SUB)
o.append(f'<line x1="{lx+594}" y1="{ly0+16}" x2="{lx+644}" y2="{ly0+16}" stroke="{TEAL}" stroke-width="2.6" stroke-dasharray="8 6" marker-end="url(#ah)"/>'); text(lx+652,ly0+21,'Emergency',14,500,SUB)

LW=172; X0=M+LW+12; SHW=330; RG=64; GAP=18
CX0=X0+SHW+RG; CW=(W-M-CX0-2*GAP)/3
def colx(c): return CX0+c*(CW+GAP)
# column headers
HY=132
rect(X0,HY,SHW,52,'#fff',BOR,8,None,1.3)
img('entra-id',X0+16,HY+12,28); img('github',X0+50,HY+12,28)
text(X0+90,HY+33,'Shared: Entra ID and GitHub',16,600)
for c,(lg,n,fill,st) in enumerate([('aws','AWS','#FFF6E8','#EDC27E'),('azure','Azure','#EDF4FC','#A4C6EA'),('google-cloud','Google Cloud','#EEF7F0','#A9D6B6')]):
    x=colx(c); rect(x,HY,CW,52,fill,st,8,None,1.4)
    img(lg,x+16,HY+10,32); text(x+60,HY+34,n,21,700)

def lane(ly,lh,name,sub,ic,kind='i',amber=False):
    rect(M,ly,W-2*M,lh,'#F7F0E4' if amber else '#ECF0EE','#F7F0E4' if amber else '#ECF0EE',10)
    rect(M+10,ly+10,LW-10,lh-20,'#FBF6EC' if amber else TINT,'#EAD3A8' if amber else '#B9D6D8',8)
    if kind=='i': img(ic,M+26,ly+26,48)
    else: nic(ic,M+26,ly+26,48)
    text(M+26,ly+108,name,24,700)
    for j,l in enumerate(sub): text(M+26,ly+134+j*20,l,14,500,SUB)
def card(x,y,w,h,title,ic=None,n=None,dash=None,ts=18):
    rect(x,y,w,h,'#fff',BOR,8,dash,1.3)
    tx=x+16
    if n: circ(x+28,y+30,n); tx=x+52
    elif ic: img(ic,x+16,y+15,28); tx=x+54
    text(tx,y+36,title,ts,700)
    o.append(f'<line x1="{x+16}" y1="{y+56}" x2="{x+w-16}" y2="{y+56}" stroke="{RULE}"/>')
def row(x,y,kind,h,a,b):
    if kind=='i': img(h,x,y+2,26)
    else: nic(h,x+1,y+3,24)
    text(x+38,y+15,a,16,600); text(x+38,y+35,b,14,500,SUB)
def fan(ly,sy,dash=None,label=''):
    """From the shared card's right edge, up to a rail, then down into each cloud card."""
    gx=X0+SHW+RG/2; ry=ly+30; ex=colx(2)+CW/2; sw=SW if not dash else 2.6
    pathT(f'M{X0+SHW} {sy} H{gx} V{ry} H{ex}',dash,sw,False)
    if label: text(gx+14,ry-8,label,14,600,TEAL,mono=True)
    for c in range(3):
        cx=colx(c)+CW/2
        o.append(f'<line x1="{cx}" y1="{ry}" x2="{cx}" y2="{ly+58-6}" stroke="{TEAL}" stroke-width="{sw}"{" stroke-dasharray=%s" % chr(34)+dash+chr(34) if dash else ""} marker-end="url(#ah)"/>')

def block(ly,lh,shared,clouds,dash=None,label=''):
    sh=lh-28; sy=ly+14
    t,ic,n,lines,pills=shared
    card(X0,sy,SHW,sh,t,n=n)
    (nic(ic,X0+SHW-44,sy+16,28) if ic in P else img(ic,X0+SHW-44,sy+16,28))
    for j,l in enumerate(lines): text(X0+16,sy+84+j*24,l,16,500)
    for k,(kind,lab) in enumerate(pills):
        py=sy+sh-14-sum(32+20*l2.count('\n') for _,l2 in pills[k:])-8*(len(pills)-1-k)
        (gate if kind=='g' else alert)(X0+12,py,SHW-24,lab)
    ch=lh-72; cy=ly+58
    for c,cl in enumerate(clouds):
        t,ic,rows,(kind,lab)=cl[:4]
        x=colx(c); card(x,cy,CW,ch,t,ic,dash=None,ts=18)
        if len(cl)>4:
            cwid=len(cl[4])*8+22; rect(x+CW-16-cwid,cy+17,cwid,26,TINT,'#B9D6D8',13); text(x+CW-16-cwid/2,cy+35,cl[4],14,600,TEAL,'middle')
        for j,r in enumerate(rows): row(x+16,cy+68+j*46,*r)
        (gate if kind=='g' else alert)(x+12,cy+ch-46,CW-24,lab)
    fan(ly,sy+sh/2,dash,label)

# 1 people
Y1=208; L1=350
lane(Y1,L1,'People',['Teams have','read-only access;','infrastructure','changes use','pipelines (GR-05)'],'entra-id')
block(Y1,L1,('Identity: Entra ID','entra-id','1',['One identity provider.','SailPoint governs eligibility','for each cld-* group; Entra','PIM manages activation.'],[('g','Phishing-resistant MFA'),('g','PIM: ticket and approval'),('g','No standing admin,\nexcept emergency accounts')]),[
 ('IAM Identity Center','aws-iam-identity-center',[('i','entra-id','Entra ID federation','SAML federation, SCIM provisioning'),('i','aws-iam-role','Permission sets','Sessions of 4 or 8 hours'),('n','eye','Teams','lz-readonly on their account')],('g','SCP restricts unauthorised changes')),
 ('Azure roles','azure-management-groups',[('i','entra-id','Native sign-in','Entra ID is Azure\'s own'),('i','azure-pim','Platform roles','Held only while PIM is active'),('n','eye','Teams','Reader on their subscription')],('g','Reader only, PIM alerts')),
 ('Cloud Identity','gcp-identity',[('i','entra-id','Entra ID federation','SAML sign-in, SCIM sync'),('i','gcp-security','Privileged Access Manager','Admin roles just in time'),('n','eye','Teams','Viewer on their project')],('g','IAM deny restricts unauthorised changes')),
],label='Entra ID federation / native sign-in')
# 2 pipelines
Y2=Y1+L1+12; L2=330
lane(Y2,L2,'Pipelines',['Keyless deploy','through GitHub','OIDC (GR-09)'],'github-actions')
block(Y2,L2,('CI/CD: GitHub Actions','github-actions','2',['The platform repo, or a','team repo from vending,','gets a short-lived OIDC','token. Its claims name the','repo and the branch, PR or','environment the run is in.'],[('g','No long-lived deployment credentials')]),[
 ('IAM OIDC provider','aws-iam',[('i','aws-iam-role','lz-plan','Read-only, any branch or PR'),('i','aws-iam-role','lz-deploy','main, dev and prod only'),('n','lock','Locked pipeline roles','Only deploy and vending edit them')],('g','SCP restricts access key creation')),
 ('Managed identities','azure-managed-identity',[('i','azure-managed-identity','id-lz-plan','Reader, pull requests'),('i','azure-managed-identity','id-lz-deploy','Least privilege, azure-prod only'),('n','check','Federated credentials','One exact subject, no wildcards')],('g','No new client secrets')),
 ('Workload Identity Federation pool','gcp-security',[('i','gcp-identity','sa-lz-plan','Org read, pull requests'),('i','gcp-identity','sa-lz-deploy','gcp-prod only'),('n','check','Exact repo and environment','Pool open to bank owners only')],('g','Key creation disabled')),
],label='GitHub OIDC')
# 3 AI agents
YA=Y2+L2+12; LA=290
lane(YA,LA,'AI agents',['Every agent has','its own identity'],'bot','n')
block(YA,LA,('Agent identity','bot','3',['Each AI agent gets its','own workload identity,','no long-lived credentials,','owned by a named team.'],[('g','No shared or human identities')]),[
 ('IAM for agents','aws-iam-role',[('i','aws-iam-role','Agent roles','Made by the team repo'),('n','lock','Permissions boundary','Restricts IAM actions and model access')],('g','Permissions boundary on every agent role')),
 ('Entra Agent ID','entra-id',[('n','check','One blueprint per app','An Agent ID per agent'),('i','azure-managed-identity','Trusts the runtime','Managed identity, no secrets')],('g','Owners group sponsors each agent')),
 ('Agent Identity','gcp-identity',[('n','bot','Agents on Agent Runtime','Each with its own identity'),('n','check','Behind Agent Gateway','Models via the platform gateway')],('g','No service account keys')),
],label='Workload identity')
# 4 break-glass
Y3=YA+LA+12; L3=350
lane(Y3,L3,'Break-glass',['When federation or','the primary vault','is unavailable'],'key','n',True)
block(Y3,L3,('Emergency access','lock','4',['Two accounts per cloud,','independent of Entra','federation and the primary','vault. Hardware security','keys in fireproof safes','at two separate sites.'],[('g','Tested every quarter'),('a','Alert SecOps on any use')]),[
 ('Emergency IAM users','aws-iam',[('n','lock','Two in the management account','Hardware key MFA, no access keys'),('i','aws-iam-role','lz-break-glass role','Every account, by StackSet')],('a','EventBridge rule, every region')),
 ('Emergency Global Administrators','azure-user',[('i','entra-id','Two cloud-only accounts','On the onmicrosoft.com domain'),('i','azure-conditional-access','Excluded from policies','that could block emergency access')],('a','Sentinel analytics rule')),
 ('Emergency super admins','gcp-identity',[('n','lock','Two in Cloud Identity','Not federated, hardware keys'),('i','gcp-monitoring','Log-based metric','Matches their sign-ins')],('a','Cloud Monitoring alert')),
],dash='8 6',label='Independent emergency access')
H=Y3+L3+48
text(W-M,H-16,'github.com/euginevd/landing-zones',14,400,TEAL,'end',mono=True)
svg=wrap(W,H,'Multi-cloud landing zones: identity and access','Identity and access across AWS, Azure and Google Cloud. People sign in through Entra ID with PIM for Groups (MFA, ticket, approval, four hours at most): IAM Identity Center permission sets in AWS, Azure roles held while PIM is active, Cloud Identity with Privileged Access Manager in Google Cloud; teams get read-only access and only the pipeline writes. Pipelines sign in keylessly with a GitHub OIDC token: IAM roles lz-plan and lz-deploy, managed identities id-lz-plan and id-lz-deploy, and service accounts sa-lz-plan and sa-lz-deploy through Workload Identity Federation. AI agents: one workload identity per agent, IAM roles inside a permissions boundary, Microsoft Entra Agent ID, and Google Cloud Agent Identity. Break-glass: two accounts per cloud independent of Entra federation and the primary vault, hardware security keys held in safes at two sites, tested every quarter, and any use alerts SecOps.')
pathlib.Path(sys.argv[1] if len(sys.argv)>1 else HERE.parents[1]/'docs/images/identity.svg').write_text(svg)
