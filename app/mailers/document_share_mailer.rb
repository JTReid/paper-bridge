class DocumentShareMailer < ApplicationMailer
  def share
    @share_event = params.fetch(:share_event)
    @document = params.fetch(:document) { @share_event.documents.with_attached_file.first }
    @summary = @document.summary.to_h["summary"].presence

    attach_document

    mail(
      to: @share_event.recipient_email,
      reply_to: @share_event.reply_to_email,
      subject: @share_event.subject.presence || "PaperBridge: Document shared"
    )
  end

  private

    def attach_document
      return unless @document.file.attached?

      attachments[@document.original_filename.presence || @document.file.filename.to_s] = {
        mime_type: @document.content_type.presence || "application/octet-stream",
        content: @document.file.download
      }
    end
end
