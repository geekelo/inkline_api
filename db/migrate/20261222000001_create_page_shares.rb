class CreatePageShares < ActiveRecord::Migration[7.2]
  def change
    create_table :page_shares do |t|
      t.references :page, null: false, foreign_key: true
      t.string :email, null: false

      t.timestamps
    end

    add_index :page_shares, [:page_id, :email], unique: true
    add_index :page_shares, :email
  end
end
