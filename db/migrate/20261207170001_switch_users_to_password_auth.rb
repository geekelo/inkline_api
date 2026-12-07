class SwitchUsersToPasswordAuth < ActiveRecord::Migration[7.2]
  def up
    add_column :users, :password_digest, :string unless column_exists?(:users, :password_digest)

    # Google accounts cannot be converted to passwords; clear them.
    execute "DELETE FROM habit_states"
    execute "DELETE FROM pages"
    execute "DELETE FROM users"

    remove_index :users, :google_uid if index_exists?(:users, :google_uid)
    remove_column :users, :google_uid, :string if column_exists?(:users, :google_uid)

    change_column_null :users, :password_digest, false
    change_column_null :users, :name, false
  end

  def down
    add_column :users, :google_uid, :string unless column_exists?(:users, :google_uid)
    change_column_null :users, :name, true
    change_column_null :users, :password_digest, true
    remove_column :users, :password_digest if column_exists?(:users, :password_digest)
    add_index :users, :google_uid, unique: true unless index_exists?(:users, :google_uid)
  end
end
