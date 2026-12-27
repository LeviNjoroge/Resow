# Data protection impact assessment

*Draft 1, 27 December 2026. Owner: Levi Njoroge Jr. Review before Phase 7, before public launch, and after any change to sharing, login or storage.*

## Why this is needed

Kenya's Data Protection Act asks for an assessment before processing that is likely to be high risk (section 31). The 2021 General Regulations list sensitive data among the examples (regulation 49). Notes about visits can show a person's beliefs, home and family.

## What happens

1. A publisher writes notes about someone they visited. The notes stay on the publisher's device.
2. If the publisher shares that person, the device locks the chosen details, and our server holds the locked package for up to seven days.
3. The friend opens the link, and their device unlocks it. Our copy is erased.
4. In the web app, a user can turn on reminders. Our server holds a delivery address and a time, without a name.

**People affected:** those visited, who may not know that notes exist; publishers; and friends who cover.

## Is it necessary and fair?

| Question | Answer |
| --- | --- |
| Could it work with less data? | Only a name or nickname is required. Everything else is optional |
| Could it work without a server? | Yes, except for sharing and web reminders, which are optional |
| Can we read the records? | No. We have neither the device data nor the key to shared packages |
| Do visited people know? | Not from us. The public page explains what they can ask for, and the terms tell publishers to be open about notes |
| Are records kept too long? | Server data expires by itself. Device data stays until the user deletes it |

## Risks

Likelihood and harm are first estimates, before testing.

| Risk | Likelihood | Harm | What reduces it | What is left |
| --- | --- | --- | --- | --- |
| Someone picks up an unlocked phone and reads the notes | Medium | High | Encryption, optional app lock, no names on the app switcher when locked | Medium: app lock is optional |
| A link is sent to the wrong person or forwarded | Medium | High | Works once, expires in seven days, can be cancelled, accept screen before opening | Medium |
| Details are shared without the person's consent | Medium | High | A required confirmation before each share, clear terms | Medium: we cannot check it |
| Someone who asked not to be visited is visited or kept on file | Low | High | Do not call removes the notes and stops reminders | Low |
| Our server is broken into | Low | Low | Packages are locked and expire quickly, and there are no names | Low |
| The web app's storage is read by someone using the same browser | Medium | High | Plain warning during setup, advice to use a locked device | Medium |
| Notes are used to watch or pressure someone | Low | High | Terms forbid it, few fields, no bulk export of contacts | Low |
| Notification shows a name on a locked screen | Medium | Medium | Never an address or note, setting to hide names | Low |
| Notes about children | Medium | High | Terms require a parent's consent. No child-specific fields | Medium |
| Deletion fails, or an old backup brings a person back | Low | High | Tests for permanent delete, and a warning when importing | Low, once tested |
| Data is held outside Kenya | High | Medium | Locked before sending, provider agreement, consent confirmed, written transfer assessment | To agree with an adviser |

## Actions

| Action | By |
| --- | --- |
| Add the consent confirmation to Share and Hand over | Phase 7 |
| Suggest app lock after the first five people are added | Phase 5 |
| Ask before an import brings back someone who was deleted or marked Do not call | Phase 5 |
| Independent review of the sharing encryption | Before public launch |
| Test permanent delete, link expiry and the clean-up job | Phase 7 |
| Get advice on section 49, which asks for consent and safeguards before sensitive data leaves Kenya, and whether it covers data we hold only in locked form | Before Phase 7 |
| Ask a few people outside the congregation how they would feel about being in the app, and record what they say | Pilot 1 |

## Decision

- [ ] The remaining risk is acceptable, and the reasons are written here
- [ ] The remaining risk is high, so the data commissioner must be consulted before starting

Reviewed by: ____________  Date: ____________
