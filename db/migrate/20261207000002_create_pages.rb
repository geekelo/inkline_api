class CreatePages < ActiveRecord::Migration[7.2]
  def change
    create_table :pages do |t|
      t.references :user, null: false, foreign_key: true
      t.string :client_id, null: false
      t.string :title, null: false, default: "Untitled"
      t.text :todo_description, default: ""
      t.json :pads, null: false, default: []
      t.json :todos, null: false, default: []
      t.datetime :client_created_at
      t.datetime :client_updated_at

      t.timestamps
    end

    add_index :pages, [:user_id, :client_id], unique: true
  end
end
