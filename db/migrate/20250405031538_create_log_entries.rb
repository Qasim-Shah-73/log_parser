class CreateLogEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :log_entries do |t|
      t.datetime :timestamp
      t.string :request_uuid
      t.string :remote_ip
      t.string :client_ip
      t.string :country
      t.string :sticky_identifier
      t.string :referer
      t.string :path
      t.string :http_method
      t.string :controller
      t.string :action
      t.float :duration
      t.float :view_duration
      t.float :db_duration
      t.string :format

      t.timestamps
    end

    # Adding indexes for optimization
    add_index :log_entries, :request_uuid, unique: true
    add_index :log_entries, :country
  end
end
