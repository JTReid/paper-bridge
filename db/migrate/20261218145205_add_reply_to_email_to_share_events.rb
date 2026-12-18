class AddReplyToEmailToShareEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :share_events, :reply_to_email, :string
  end
end
