# Document Sharing Runbook

This runbook protects the document sharing behavior implemented in the Rails app
today.

Important: current sharing sends one document's original file as an email
attachment. The product requirements also describe tokenized, revocable,
time-limited external links. That link-based model is not implemented yet, so it belongs in future
product scope rather than this operational harness contract.

## Contract

- Sharing requires authentication.
- Each share sends exactly one document, chosen with that document's share
  button on the profile's Documents list. Checked rows are for deletion only
  and do not change what is shared.
- The form posts a single `document_id`. A missing ID, a list of IDs, or an ID
  outside the current account is refused, and no share event or email is
  created.
- The recipient picker offers saved Care Team contact names and email
  addresses. Adding a contact sends no email and grants no document access;
  sharing sends only the document chosen for that email.
- The email attachment is capped by `ShareEventsController`.
- `ShareEvent` stores account, sender, recipient email, optional reply-to
  email, subject, message, status, sent timestamp, and error message.
- Emails are sent from the PaperBridge support address. When the sender enters
  a reply-to email, the email's Reply-To is set to it so replies go there;
  otherwise replies go to the support address. A malformed reply-to email is
  refused before any email is sent.
- `SharedDocument` joins a share event to its document and requires the
  document to belong to the share account. Shares sent before the one-document
  rule may still have several.
- `DocumentShareMailer` sends the document's title, category, and full summary
  paragraph in the email body, with the original file attached. Key points are
  not included. A document without a summary is still sent with its file.
- Successful delivery marks the share event `sent`.
- Delivery failures mark the share event `failed` when a persisted share event
  exists.

## Validation

```bash
ruby scripts/paper_bridge_harness.rb sharing
```
