class AddDeviceToUser < ActiveRecord::Migration[7.2]
  def change
    change_table :users do |t|
      # Make username unique and required
      change_column_null :users, :username, false
      add_index :users, :username, unique: true
      
      # Devise database authenticatable
      t.string :encrypted_password, null: false, default: ""
      
      # JWT revocation - add with default first
      t.string :jti
    end
    
    # Populate jti for existing users
    reversible do |dir|
      dir.up do
        User.find_each do |user|
          user.update_column(:jti, SecureRandom.uuid)
        end
      end
    end
    
    # Now make it non-null and add index
    change_column_null :users, :jti, false
    add_index :users, :jti, unique: true
  end
end
