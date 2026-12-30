class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :media_type, null: false
      t.string :title, null: false
      t.string :creator
      t.string :barcode
      t.string :format
      t.string :publisher
      t.string :released
      t.string :country
      t.string :cover_url
      t.string :source
      t.string :source_id

      t.timestamps
    end

    add_index :items, :barcode
  end
end
