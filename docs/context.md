# Context

Who the platform is for, and the pressures it's under. Reef Financial Group is fictional, and so are its people, figures and systems. What the platform does about it is in the [intent](intent.md).

## The group

A listed holding company, authorised by the Australian Prudential Regulation Authority (APRA), owns three companies side by side. Trouble in one is easier to keep away from the others, and customer deposits stay ring-fenced in the bank.

| Company | Code | What it does | Size | On the platform |
| --- | --- | --- | --- | --- |
| Reef Bank | `bank` | A bank licensed by APRA | About 2 million customers and A$100 billion in assets | [aml-agents](https://github.com/euginevd/aml-agents) |
| The travel company | `travel` | Sells travel insurance that an outside insurer underwrites | About 40,000 claims a year | [travel-claims](https://github.com/euginevd/travel-claims) |
| The health fund | `health` | A private health fund, with hospital and extras cover | About 300,000 members | Nothing yet |
| Reef Financial Group | `group` | The holding company, for apps every company uses | | [arch-desk](https://github.com/euginevd/arch-desk) |

Risk, technology, security, finance, legal, people and internal audit are group functions, shared by every company.

## Drivers

- **Easier to deal with:** quick answers, loans and claims.
- **Growth:** more customers, and new companies added without starting from scratch.
- **Lower cost to serve:** less manual work in the back office.
- **Trust:** money and personal details are safe, and customers are treated fairly.
- **Clean record with regulators:** every obligation met on time, with proof.

## Top risks

The group's risks, its appetite for each kind and who owns them are in reef-architecture: [risks](https://github.com/euginevd/reef-architecture/blob/main/risk/risks.md) and [appetite](https://github.com/euginevd/reef-architecture/blob/main/risk/appetite.md).

## Who decides

- **Technology:** the chief information security officer (CISO) and the head of cloud report to the chief information officer. The head of cloud runs this platform.
- **Approvals:** the architecture review board checks designs. The change advisory board approves changes to live systems, with routine ones approved in advance. The model risk committee approves any model before it's used.
- **Accountability:** each company keeps its own board, which stays answerable for its information security even when it relies on a group service.

## Rules that apply

The laws each company has to meet are in [reef-architecture's rules](https://github.com/euginevd/reef-architecture/blob/main/compliance/rules.md), with [what covers each one](https://github.com/euginevd/reef-architecture/blob/main/compliance/obligations.md) and [who gets told, by when](https://github.com/euginevd/reef-architecture/blob/main/compliance/deadlines.md). For this platform:

- **It's managed like a key supplier,** and so are the big cloud providers, because CPS 230, the operational risk standard, applies to the holding company as well.
- **It's built to the strictest rule any company faces,** and one set of controls covers all three.
