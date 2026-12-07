class AddPasswordResetToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :reset_password_digest, :string
    add_column :users, :reset_password_sent_at, :datetime
    add_index :users, :reset_password_digest, unique: true
  end
end
