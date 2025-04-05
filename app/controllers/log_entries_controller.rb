class LogEntriesController < ApplicationController
  before_action :set_filters, only: :index

  def new; end

  def create
    result = LogParserService.process_file(params[:log_file])
    respond_with_result(result, success_redirect: log_entries_path, failure_render: :new)
  end

  def index
    @log_entries = fetch_log_entries
    @summary = @log_entries.format_summary

    respond_with_data({ log_entries: @log_entries, summary: @summary })
  rescue => e
    respond_with_error("Error loading logs: #{e.message}")
  end

  private

  def set_filters
    @country = params[:country]
    @sort_order = params[:sort_order] || "asc"
  end

  def fetch_log_entries
    LogEntry
      .filter_by_country(@country)
      .sorted_by_duration(@sort_order)
  end

  def respond_with_result(result, success_redirect:, failure_render:)
    if result[:status] == :ok
      respond_with_success(result[:message], redirect: success_redirect, status: :created)
    else
      respond_with_failure(result[:error] || "An error occurred", render: failure_render)
    end
  end

  def respond_with_data(data, status: :ok)
    respond_to do |format|
      format.html
      format.json { render json: data, status: status }
    end
  end

  def respond_with_success(message, redirect: nil, status: :ok)
    respond_to do |format|
      format.html { redirect_to redirect, notice: message } if redirect
      format.json { render json: { message: message }, status: status }
    end
  end

  def respond_with_failure(message, render: nil, status: :unprocessable_entity)
    respond_to do |format|
      if render
        format.html do
          flash[:alert] = message
          render render
        end
      end
      format.json { render json: { error: message }, status: status }
    end
  end

  def respond_with_error(message, status: :internal_server_error)
    Rails.logger.error(message)
    respond_with_failure(message, redirect: root_path, status: status)
  end
end