# Compliance checklist

These are working drafts, not legal advice. A Kenyan advocate who handles data protection should read the starred items before real people use sharing.

## Fill these blanks

| Blank | Where it appears |
| --- | --- |
| [PRIVACY EMAIL] | All public pages, Play listing. Use an address you will read for years |
| [EU REPRESENTATIVE], [UK REPRESENTATIVE] | Privacy policy. Remove that paragraph until Europe opens |
| [EFFECTIVE DATE] | The day the pages go live |
| [SUPABASE REGION] | Privacy policy, data register, impact assessment, letter |
| [WEBSITE HOST] | Privacy policy, data register |
| [MAP PROVIDER], [MAP PROVIDER'S REQUIRED CREDIT] | Privacy policy, data register, notices, Play answers |

Your name (Levi Njoroge Jr) and Kericho County are filled in. Check that the name matches your ID and your Google Play account exactly. The letter also needs a date, staff number and turnover.

Run `grep -rn "\[[A-Z]" legal compliance` to find any that are left.

## The documents

| Document | For | Goes where |
| --- | --- | --- |
| `legal/privacy-policy.md` ★ | Users, Google | `resow.lensor.tech/privacy`, Play Console, and More, About |
| `legal/terms-of-use.md` ★ | Users | `/terms`, and More, About |
| `legal/if-someone-saved-your-details.md` | People who were visited | `/your-details` |
| `legal/notices.md` | Everyone | `/notices`, and More, About |
| `impact-assessment.md` ★ | You, the data commissioner | Private |
| `letter-to-data-commissioner.md` ★ | The data commissioner | Send before Phase 7 |
| `europe.md` ★ | You, a European lawyer | Private |
| `data-register.md` | You | Private |
| `requests-and-incidents.md` | You | Private |
| `play-console-answers.md` | Google Play | Copy into Play Console |
| `in-app-wording.md` | The coding assistant | The app |

Google wants the privacy policy on a public web page that is [not a PDF, and not open to editing by others](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en). It must also be reachable inside the app.

## Before launch

- [ ] **Now:** send the letter to the data commissioner. If the impact assessment has to be submitted, the law asks for it [60 days before](https://www.odpc.go.ke/wp-content/uploads/2024/02/TheDataProtectionAct__No24of2019.pdf) the processing starts, so this can hold up launch
- [ ] Have the starred documents reviewed
- [ ] Choose the server region, map provider and website host, then fill the blanks
- [ ] Accept [Supabase's data processing terms](https://supabase.com/legal/dpa) and save a copy
- [ ] Complete and keep a written transfer assessment for every provider outside Kenya
- [ ] Decide where the app is offered (see below)
- [ ] Confirm that the finished app matches every statement in the privacy policy
- [ ] Publish the public pages, and open each link while signed out
- [ ] Fill in the Play forms from `play-console-answers.md`

## Europe

Europe is part of the plan. In 2018 the EU's top court ruled that notes from door-to-door preaching [must follow EU data protection law](https://curia.europa.eu/jcms/jcms/p1_1189415/en), so the way in is to meet those rules. `europe.md` lists the steps.

Launch in Kenya and other checked countries first, and turn Europe on in Google Play when that list is done. Use an EU server region from the start.

## Registration in Kenya

Small organisations are exempt when turnover is below KSh 5 million **and** they have fewer than ten staff, unless they work in a [listed field](https://www.odpc.go.ke/wp-content/uploads/2024/03/THE-DATA-PROTECTION-REGISTRATION-OF-DATA-CONTROLLERS-AND-DATA-PROCESSORS-REGULATIONS-2021.pdf). Resow does not appear to be in one. However, the commissioner's own checklist says [non-profits and religious organisations must register](https://www.odpc.go.ke/wp-content/uploads/2025/07/Data-Controllers-360-Degrees-Compliance-Requirements.-Z-Card.pdf). Resow is one person's project and not a religious body, but the letter asks so that you have the answer in writing.

If you do register, the listed fee for the smallest group is KSh 4,000, then KSh 2,000 every two years. Confirm the current amount.

Being exempt from registration does not exempt you from the rest of the law.

## Later

Login, cloud backup, analytics, crash reporting or an App Store version each change what these documents say. Update them first, then release.
