class CreateLibraryStates < ActiveRecord::Migration[7.2]
  def change
    create_table :library_states do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.json :payload, null: false, default: {}

      t.timestamps
    end
  end
end
