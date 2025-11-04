class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.uuid :uuid
      t.boolean :guest, default: true
      t.string :username

      t.timestamps
    end
    add_index :users, :uuid, unique: true
  end
end
