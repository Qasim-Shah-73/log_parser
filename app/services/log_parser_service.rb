class LogParserService
  require "time"

  def self.process_file(uploaded_file)
    return { error: "No file uploaded", status: :bad_request } unless uploaded_file

    valid_entries = []
    skipped_entries = 0

    uploaded_file.open.each_line do |line|
      entry = parse_line(line)
      entry ? valid_entries << entry : skipped_entries += 1
    end

    LogEntry.transaction { LogEntry.insert_all(valid_entries) if valid_entries.any? }

    { message: "Log file processed", valid: valid_entries.size, skipped: skipped_entries, status: :ok }
  rescue => e
    Rails.logger.error "Log parsing error: #{e.message}"
    { error: "Internal server error", status: :internal_server_error }
  end

  private

  def self.parse_line(line)
    return nil unless line.include?("method=GET") || line.include?("method=POST")

    begin
      log_data = extract_key_value_pairs(line)

      {
        timestamp: parse_timestamp(log_data[:timestamp]),
        pid: log_data[:pid],
        request_uuid: log_data[:uuid],
        http_method: log_data[:method],
        controller: log_data[:controller],
        action: log_data[:action],
        duration: log_data[:duration].to_f.round(2),
        remote_ip: log_data[:remote_ip] || "unknown",
        client_ip: log_data[:connectingip] || "unknown",
        country: log_data[:ipcountry].presence || "Unknown",
        sticky_identifier: log_data[:auid] || log_data[:muid] || "unknown",
        referer: log_data[:referer].presence || "unknown",
        format: log_data[:format] || "unknown",
        created_at: Time.current,
        updated_at: Time.current
      }
    rescue => e
      Rails.logger.warn "Skipping malformed log line: #{line}. Error: #{e.message}"
      nil
    end
  end

  def self.extract_key_value_pairs(line)
    data = {}

    # Extract key-value pairs like method=GET
    line.scan(/(\w+)=("(?:[^"\\]|\\.)*"|\S+)/).each do |key, value|
      value = value.gsub(/\A"|"\Z/, '')
      data[key.downcase.to_sym] = value
    end

    # Extract bracket pairs like [uuid:xyz]
    line.scan(/\[(\w+(?:-\w+)*):([^\]]*)\]/).each do |key, value|
      data[key.downcase.gsub('-', '_').to_sym] = value
    end

    # Extract timestamp
    data[:timestamp] ||= line[/\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} [+-]\d{4})\]/, 1]

    # Extract PID from [unicorn:12345]
    if pid_match = line.match(/\[unicorn:(\d+)\]/)
      data[:pid] = pid_match[1]
    end

    # Set default values for required fields
    data[:remote_ip] = data[:remote_ip] || "unknown"
    data[:connectingip] = data[:connectingip] || "unknown"
    data[:referer] = data[:referer] || "unknown"
    data[:format] = data[:format] || "unknown"
    
    data[:auid] ||= data[:muid]

    data
  end

  def self.parse_timestamp(timestamp)
    return nil unless timestamp
    Time.parse(timestamp) rescue nil
  end
end