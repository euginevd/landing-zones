# Context

Who the platform is for, and the pressures it's under. Reef Financial Group is fictional, and so are its people, figures and systems. What the platform does about it is in the [intent](intent.md).

## The group

A listed holding company, authorised by the Australian Prudential Regulation Authority (APRA), owns three companies side by side. Trouble in one is easier to keep away from the others, and customer deposits stay ring-fenced in the bank.

| Company | Code | What it does | Size | On the platform |
| --- | --- | --- | --- | --- |
| Reef Bank | `bank` | A bank licensed by APRA | About 2 million customers and A$100 billion in assets | [aml-agents](https://github.com/euginevd/aml-agents) |
| The travel company | `travel` | Sells travel insurance that an outside insurer underwrites | About 40,000 claims a year | [travel-claims](https://github.com/euginevd/travel-claims) |
| The health fund | `health` | A private health fund, with hospital and extras cover | About 300,000 members | Nothing yet |

Risk, technology, security, finance, legal, people and internal audit are group functions, shared by every company.

## Drivers

- **Easier to deal with:** quick answers, loans and claims.
- **Growth:** more customers, and new companies added without starting from scratch.
- **Lower cost to serve:** less manual work in the back office.
- **Trust:** money and personal details are safe, and customers are treated fairly.
- **Clean record with regulators:** every obligation met on time, with proof.

## Top risks

- **Customer data:** stolen, leaked, or mixed between companies.
- **Service outages:** payments or claims down for longer than their limit.
- **Third parties:** a key supplier fails or changes its terms.
- **Contagion:** a problem in one company spreads to another.
- **Model risk:** a model, artificial intelligence (AI) included, gives wrong answers that people rely on.

The group has no appetite for customer data reaching another company without a lawful reason, a low one for data, security and outages, and a moderate one for change that's tested and can be undone.

## Who decides

- **Technology:** the chief information security officer (CISO) and the head of cloud report to the chief information officer. The head of cloud runs this platform.
- **Approvals:** the architecture review board checks designs. The change advisory board approves changes to live systems, with routine ones approved in advance. The model risk committee approves any model before it's used.
- **Accountability:** each company keeps its own board, which stays answerable for its information security even when it relies on a group service.

## Rules that apply

| Rule | Bank | Travel | Health |
| --- | --- | --- | --- |
| APRA CPS 230, operational risk | Yes | Through the group and its underwriter | Yes |
| APRA CPS 234, information security | Yes | Through the group and its underwriter | Yes |
| Financial Accountability Regime | Yes | No, unless it becomes material to the parent | Yes |
| Privacy Act 1988 | Yes | Yes, medical claims are sensitive | Yes, nearly everything is sensitive |
| Anti-money laundering and counter-terrorism financing Act | Yes | No | No |

- **The parent counts too:** CPS 230 applies to an authorised holding company, which has to see that it's applied across every company. So this platform and the big cloud providers are managed like key suppliers.
- **Data stays apart:** companies can't share health data or anything about a suspicious matter report. Other customer data crosses only through an approved interface that returns the smallest answer that works.
- **The platform is built to the strictest rule any company faces,** and one set of controls covers all three.
