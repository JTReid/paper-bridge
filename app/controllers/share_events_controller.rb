class ShareEventsController < ApplicationController
  MAX_ATTACHMENT_BYTES = 20.megabytes

  before_action :authenticate_user!

  def create
    document = selected_document
    share_event = build_share_event

    if document.nil?
      redirect_back fallback_location: documents_path_fallback, alert: "Choose a document to share."
      return
    end

    if attachment_bytes(document) > MAX_ATTACHMENT_BYTES
      redirect_back fallback_location: documents_path_fallback, alert: "This file is too large to send by email."
      return
    end

    share_event.save!
    share_event.documents = [ document ]

    DocumentShareMailer.with(share_event: share_event).share.deliver_now
    share_event.mark_sent!

    redirect_back fallback_location: documents_path_fallback, notice: "Document shared with #{share_event.recipient_email}."
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: documents_path_fallback, alert: e.record.errors.full_messages.to_sentence
  rescue StandardError => e
    share_event&.mark_failed!(e) if share_event&.persisted?
    log_share_delivery_failure(e, share_event)
    redirect_back fallback_location: documents_path_fallback, alert: "Document could not be shared."
  end

  private

    def share_event_params
      params.require(:share_event).permit(:recipient_email, :reply_to_email, :subject, :message, :document_id)
    end

    def selected_document
      current_account.documents.with_attached_file.find_by(id: share_event_params[:document_id])
    end

    def build_share_event
      current_account.share_events.new(
        sender: current_user,
        recipient_email: share_event_params[:recipient_email],
        reply_to_email: share_event_params[:reply_to_email],
        subject: share_event_params[:subject],
        message: share_event_params[:message],
        status: :pending
      )
    end

    def attachment_bytes(document)
      document.file.attached? ? document.file.blob.byte_size : 0
    end

    def documents_path_fallback
      dependent = current_account.dependents.find_by(id: params[:dependent_id])
      dependent ? dependent_documents_path(dependent) : dashboard_path
    end

    def log_share_delivery_failure(error, share_event)
      logger.error(
        [
          "document_share_delivery_failed",
          "share_event_id=#{share_event&.id || "none"}",
          "account_id=#{current_account&.id || "none"}",
          "error_class=#{error.class.name}",
          "error_message=#{error.message.to_s.squish}"
        ].join(" ")
      )
    end
end
