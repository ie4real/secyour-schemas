# secyour-schemas

Public credential schemas for SecYour-issued verifiable credentials (iden3 /
Privado format: JSON schema + JSON-LD context per type).

**This repo must stay public** — the issuer node fetches schemas by raw URL at
issuance time, and any verifier needs them to interpret proofs.

| Type | JSON schema | JSON-LD context |
|---|---|---|
| `PurchaseReceipt` | `schemas/PurchaseReceipt.json` | `schemas/PurchaseReceipt.jsonld` |
| `ProfileIdentity` | `schemas/ProfileIdentity.json` | `schemas/ProfileIdentity.jsonld` |
| `ProfileContact` | `schemas/ProfileContact.json` | `schemas/ProfileContact.jsonld` |
| `ProfileWork` | `schemas/ProfileWork.json` | `schemas/ProfileWork.jsonld` |
| `ProfileGovernmentIds` | `schemas/ProfileGovernmentIds.json` | `schemas/ProfileGovernmentIds.jsonld` |
| `VerifiedHuman` | `schemas/VerifiedHuman.json` | `schemas/VerifiedHuman.jsonld` |
| `Passport` | `schemas/Passport.json` | `schemas/Passport.jsonld` |
| `DrivingLicence` | `schemas/DrivingLicence.json` | `schemas/DrivingLicence.jsonld` |
| `ProofOfAddress` | `schemas/ProofOfAddress.json` | `schemas/ProofOfAddress.jsonld` |
| `ProfileContact` (version 2) | `schemas/ProfileContact-v2.json` | `schemas/ProfileContact-v2.jsonld` |
| `ProfileWork` (version 2) | `schemas/ProfileWork-v2.json` | `schemas/ProfileWork-v2.jsonld` |
| `ProfileSocial` | `schemas/ProfileSocial.json` | `schemas/ProfileSocial.jsonld` |
| `VerifiedHuman` (version 2) | `schemas/VerifiedHuman-v2.json` | `schemas/VerifiedHuman-v2.jsonld` |
| `Vehicle` | `schemas/Vehicle.json` | `schemas/Vehicle.jsonld` |

Raw URLs (what goes into issuance requests / verifier queries):

```
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/PurchaseReceipt.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/PurchaseReceipt.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileIdentity.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileIdentity.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileContact.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileContact.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileWork.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileWork.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileGovernmentIds.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileGovernmentIds.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/VerifiedHuman.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/VerifiedHuman.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/Passport.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/Passport.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/DrivingLicence.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/DrivingLicence.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProofOfAddress.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProofOfAddress.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileContact-v2.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileContact-v2.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileWork-v2.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileWork-v2.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileSocial.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/ProfileSocial.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/VerifiedHuman-v2.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/VerifiedHuman-v2.jsonld
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/Vehicle.json
https://raw.githubusercontent.com/ie4real/secyour-schemas/master/schemas/Vehicle.jsonld
```

## PurchaseReceipt

Merchant-confirmed purchase attestation, issued by SecYour on behalf of an SP.
Design notes:

- `amountCents` is an **integer** so reward grantors can run ZK range queries
  ("amountCents >= 7000 AND productId == X") without seeing anything else.
- `orderRefHash = keccak256(orderRef ++ salt)` — the raw merchant order id
  never enters SecYour's DB or any credential; the salt lives in SecYour's
  `purchases` row so a claimed order id can be verified later.
- Refunds/chargebacks: the credential is **revoked** at the issuer; any later
  non-revocation proof fails. Reward grantors should delay release past the
  merchant's return window.
- Subscriptions: one receipt per billing period (`periodStart`/`periodEnd`).

Schemas are immutable once published — issued credentials reference them by
URL. To change a type, add a new version file (e.g. `PurchaseReceipt-v2.json`)
rather than editing in place.

## Profile credentials

`attestation` is set by the issuer (SecYour), never by the app: `self-declared` values were typed by the user; `partner-verified` were checked by a verification partner.

### Social media handles (versions and a new type)

`ProfileSocial` is a new profile credential. Every claim is optional text (a handle
or a profile link): `facebook`, `instagram`, `tiktok`, `snapchat`, `x`, plus
`attestation`.

`ProfileContact` and `ProfileWork` gained claims, so they have a second version
rather than an edit in place: `ProfileContact-v2` adds `telegram` and `signal`,
`ProfileWork-v2` adds `linkedin`. Version 1 stays as it is and credentials issued
under it stay valid. The credential `type` is unchanged (`ProfileContact`,
`ProfileWork`); only the schema and context URLs differ, and so does the schema
hash a proof is checked against, so a proof request must name the context of the
version the credential was issued under. The claim names that already existed
keep the same vocabulary IRIs in both versions. File naming for later versions:
`<Type>-v2.json` and `<Type>-v2.jsonld`, as for `PurchaseReceipt` above.

## VerifiedHuman

A verification partner confirmed that a live person completed a check on the date
in `checkedAt`. Claims: `attestation`, `checkedAt` (yyyymmdd, UTC),
`livenessScore` (0-100) and, from version 2, `livenessMethod`: `passive` (one
photo) or `active` (movement on prompt), so a verifier can require `active`. No
image or biometric data is in the credential. Version 1 stays as it is and
credentials issued under it stay valid; a proof request must name the context of
the version it asks about.

## Passport

Partner-checked passport. Claims: `attestation`, `givenName`, `familyName`,
`birthday`, `nationality`, `issuingCountry`, `documentNumber`, `issuedAt`
(optional), `expiresOn`, `checkedAt`, `scanHashHi`, `scanHashLo`,
`portraitHashHi`, `portraitHashLo`. Expiry of the credential = document expiry
(`expiresOn`). `attestation` is `chip-verified` only when the chip was read and
its signature verified, otherwise `partner-verified`.

- Countries are ISO 3166-1 alpha-3, uppercase; dates are yyyymmdd integers (UTC).
- Each image hash is a SHA-256 split into two strings of 32 lower-case hex
  characters (`...Hi` first half, `...Lo` second half). Strings, not integers,
  because a 128-bit number does not survive JSON number handling.

## DrivingLicence

Partner-checked driving licence. Required claims: `attestation`, `givenName`,
`familyName`, `birthday`, `documentNumber`, `issuingCountry`, `expiresOn`,
`checkedAt`, `frontHashHi`, `frontHashLo`, `portraitHashHi`, `portraitHashLo`.
Optional claims: `issuedAt`, `issuingAuthority` (for example RSA or a US state
DMV), the address parts `street`, `city`, `region`, `postalCode`,
`addressCountry` (only licences that print an address), `sex` (`M`, `F` or `X`,
omitted when unknown), `categories` (comma-separated, upper case, for example
`AM,B,BE`), `heightCm`, `weightKg` (integers), `eyeColour`, and
`backHashHi`, `backHashLo` (single-sided licences have no back).
Expiry of the credential = document expiry (`expiresOn`), set by the issuer.
`attestation` is `partner-verified`.

- Countries are ISO 3166-1 alpha-3, uppercase; dates are yyyymmdd integers (UTC).
- Each image hash is a SHA-256 split into two strings of 32 lower-case hex
  characters (`...Hi` first half, `...Lo` second half), as in `Passport`.

## ProofOfAddress

Partner-checked proof of address. Required claims: `attestation`, `givenName`,
`familyName`, `documentType` (`utility_bill`, `bank_statement`, `government` or
`other`), `documentIssuer` (for example Electric Ireland), `issuedAt` (the
document's date), `street`, `city`, `addressCountry`, `checkedAt`,
`scanHashHi`, `scanHashLo`. Optional claims: `region`, `postalCode`.
`givenName` and `familyName` are the names from the holder's verified ID (a
passport or driving licence); the partner matched them to the name on the
document. The address is split into parts so a verifier can ask only what it
needs (for example `addressCountry = IRL`). There is no expiry claim. `attestation` is
`partner-verified`.

- The issuer of the document is `documentIssuer`, not `issuer`: a claim named
  `issuer` clashes with the protected `issuer` term of the W3C credentials
  context and breaks JSON-LD expansion.
- `addressCountry` is ISO 3166-1 alpha-3, uppercase; dates are yyyymmdd
  integers (UTC); the scan hash is split as in `Passport`.
