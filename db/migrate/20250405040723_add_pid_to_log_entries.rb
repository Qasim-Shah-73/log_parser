class AddPidToLogEntries < ActiveRecord::Migration[8.0]
  def change
    add_column :log_entries, :pid, :string
  end
end
