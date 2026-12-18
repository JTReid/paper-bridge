require "test_helper"

class ShareEventsControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    post share_events_path, params: {
      share_event: {
        recipient_email: "recipient@example.test",
        document_id: documents(:advance_directive).id
      }
    }

    assert_redirected_to new_user_session_path
  end

  test "shares one account document by email attachment" do
    document = documents(:advance_directive)
    document.file.attach(
      io: file_fixture("sample.txt").open,
      filename: document.original_filename,
      content_type: document.content_type
    )
    sign_in users(:family_admin)

    assert_difference -> { ShareEvent.count }, 1 do
      assert_difference -> { SharedDocument.count }, 1 do
        assert_emails 1 do
          post share_events_path(dependent_id: document.dependent_id), params: {
            share_event: {
              recipient_email: "recipient@example.test",
              reply_to_email: "parent@example.test",
              subject: "Please review",
              message: "Attached for review.",
              document_id: document.id
            }
          }, headers: { "HTTP_REFERER" => dependent_documents_url(document.dependent) }
        end
      end
    end

    share_event = ShareEvent.order(:created_at).last
    email = ActionMailer::Base.deliveries.last

    assert_redirected_to dependent_documents_path(document.dependent)
    assert_equal "sent", share_event.status
    assert_equal accounts(:greenfield), share_event.account
    assert_equal users(:family_admin), share_event.sender
    assert_equal "recipient@example.test", share_event.recipient_email
    assert_equal "parent@example.test", share_event.reply_to_email
    assert_equal [ document ], share_event.documents.to_a
    assert_equal [ "recipient@example.test" ], email.to
    assert_equal [ "parent@example.test" ], email.reply_to
    assert_equal "Please review", email.subject
    assert_equal "advance-directive.txt", email.attachments.first.filename
  end

  test "does not share a document outside the current account" do
    outside_document = documents(:outside_account)
    outside_document.file.attach(
      io: file_fixture("sample.txt").open,
      filename: outside_document.original_filename,
      content_type: outside_document.content_type
    )
    sign_in users(:family_admin)

    assert_no_difference -> { ShareEvent.count } do
      assert_no_emails do
        post share_events_path(dependent_id: dependents(:emma).id), params: {
          share_event: {
            recipient_email: "recipient@example.test",
            document_id: outside_document.id
          }
        }
      end
    end

    assert_equal "Choose a document to share.", flash[:alert]
  end

  test "does not share with a malformed reply-to email" do
    sign_in users(:family_admin)

    assert_no_difference -> { ShareEvent.count } do
      assert_no_emails do
        post share_events_path(dependent_id: dependents(:emma).id), params: {
          share_event: {
            recipient_email: "recipient@example.test",
            reply_to_email: "not-an-email",
            document_id: documents(:advance_directive).id
          }
        }
      end
    end

    assert_equal "Reply-to email is invalid", flash[:alert]
  end

  test "does not create a share event without a document" do
    sign_in users(:family_admin)

    assert_no_difference -> { ShareEvent.count } do
      assert_no_emails do
        post share_events_path(dependent_id: dependents(:emma).id), params: {
          share_event: {
            recipient_email: "recipient@example.test",
            document_id: ""
          }
        }
      end
    end

    assert_redirected_to dependent_documents_path(dependents(:emma))
    assert_equal "Choose a document to share.", flash[:alert]
  end

  test "does not share several documents in one email" do
    second_document = Document.create!(
      account: accounts(:greenfield),
      dependent: dependents(:emma),
      user: users(:family_admin),
      title: "Second Document",
      category: :general,
      file: { io: file_fixture("sample.txt").open, filename: "second.txt", content_type: "text/plain" }
    )
    sign_in users(:family_admin)

    assert_no_difference -> { ShareEvent.count } do
      assert_no_emails do
        post share_events_path(dependent_id: dependents(:emma).id), params: {
          share_event: {
            recipient_email: "recipient@example.test",
            document_id: [ documents(:advance_directive).id, second_document.id ]
          }
        }
      end
    end

    assert_equal "Choose a document to share.", flash[:alert]
  end

  test "marks share event failed when email delivery fails" do
    document = documents(:advance_directive)
    document.file.attach(
      io: file_fixture("sample.txt").open,
      filename: document.original_filename,
      content_type: document.content_type
    )
    sign_in users(:family_admin)

    failing_delivery = Class.new do
      def share
        self
      end

      def deliver_now
        raise StandardError, "SES delivery rejected"
      end
    end.new

    mailer_class = DocumentShareMailer.singleton_class
    mailer_class.alias_method :with_without_delivery_failure, :with
    DocumentShareMailer.define_singleton_method(:with) { |*| failing_delivery }

    begin
      assert_difference -> { ShareEvent.count }, 1 do
        post share_events_path(dependent_id: document.dependent_id), params: {
          share_event: {
            recipient_email: "recipient@example.test",
            subject: "Please review",
            message: "Attached for review.",
            document_id: document.id
          }
        }, headers: { "HTTP_REFERER" => dependent_documents_url(document.dependent) }
      end
    ensure
      mailer_class.alias_method :with, :with_without_delivery_failure
      mailer_class.remove_method :with_without_delivery_failure
    end

    share_event = ShareEvent.order(:created_at).last

    assert_redirected_to dependent_documents_path(document.dependent)
    assert_equal "failed", share_event.status
    assert_equal "SES delivery rejected", share_event.error_message
    assert_equal "Document could not be shared.", flash[:alert]
  end
end
