class AddMetaToPages < ActiveRecord::Migration[7.2]
  def change
    add_column :pages, :meta, :json, null: false, default: {}
  end
end
