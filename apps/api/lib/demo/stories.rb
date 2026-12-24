module Demo
  # The incidents behind the demo scenarios. Events of one operation share a request_id,
  # which is what an investigation follows.
  class Stories
    def initialize(customer, now:)
      @customer = customer
      @now = now
    end

    def csv_encoding_mismatch
      # The second attempt is a rerun of the first: same input, same failure.
      attempts = [ [ 75.hours, nil ], [ 74.hours, 1 ], [ 27.hours, nil ], [ 3.hours, nil ] ]
      attempts.each_with_index.flat_map do |(ago, retry_of), index|
        at = @now - ago
        failed_import(at, number: index + 1, retry_of:)
      end
    end

    def lock_timeout
      earlier = @now - 32.days
      latest = @now - 8.hours
      [
        *failed_closing(earlier, run_id: "closing-1"),
        closing(earlier + 50.minutes, run_id: "closing-1-retry", status: "succeeded",
          retry_of_run_id: "closing-1", failed_count: 0),
        *failed_closing(latest, run_id: "closing-2")
      ]
    end

    # The customer's own system calls the API every 20 minutes; it began failing 10 hours ago.
    def api_failures
      api_calls { |index| index < 30 && index.odd? }
    end

    # The same failure, too seldom to be noticed by looking at this customer alone.
    def rare_api_failures
      api_calls { |index| [ 5, 14, 23 ].include?(index) }
    end

    private

    def api_calls
      (1..216).flat_map do |index|
        at = @now - (index * 20).minutes
        failing = yield index
        request_id = "req-#{@customer.id}-sync-#{at.to_i}"
        request = api_request(at, request_id, "GET", "/v2/employees", failing ? 500 : 200, failing ? 5_000 : 120)
        next [ request ] unless failing

        [ request, error(at, request_id, "DatabaseTimeoutError", "社員一覧の取得が5秒以内に終わりませんでした",
          "endpoint" => "/v2/employees", "page_size" => 1_000) ]
      end
    end

    def failed_import(at, number:, retry_of:)
      request_id = "req-#{@customer.id}-import-#{number}"
      message = "3行目を読み取れません。ファイルの文字コードが設定と異なります"
      details = {
        "job_name" => "employee_csv_import", "run_id" => "import-#{number}", "status" => "failed",
        "processed_count" => 0, "failed_count" => 128, "error_class" => "CsvEncodingError", "message" => message,
        "retry_of_run_id" => retry_of && "import-#{retry_of}"
      }.compact
      [
        api_request(at, request_id, "POST", "/imports", 202, 310),
        error(at + 6.seconds, request_id, "CsvEncodingError", message,
          "file_name" => "employees.csv", "row" => 3, "expected_encoding" => "UTF-8", "detected_encoding" => "Shift_JIS"),
        { at: at + 7.seconds, type: "batch_finished", request_id:, details: }
      ]
    end

    def failed_closing(at, run_id:)
      message = "他の処理が勤怠データを使用中のため、30秒待っても開始できませんでした"
      [
        error(at - 1.second, "req-#{@customer.id}-#{run_id}", "LockWaitTimeoutError", message,
          "table" => "attendances", "waited_seconds" => 30),
        closing(at, run_id:, status: "failed", failed_count: 40, error_class: "LockWaitTimeoutError", message:)
      ]
    end

    def closing(at, run_id:, status:, **details)
      { at:, type: "batch_finished", request_id: "req-#{@customer.id}-#{run_id}",
        details: { "job_name" => "monthly_closing", "run_id" => run_id, "status" => status,
                   "processed_count" => status == "succeeded" ? 40 : 0, **details.stringify_keys } }
    end

    def api_request(at, request_id, method, path, status, duration_ms)
      { at:, type: "api_request", request_id:,
        details: { "method" => method, "path" => path, "status" => status, "duration_ms" => duration_ms } }
    end

    def error(at, request_id, error_class, message, context)
      { at:, type: "error", request_id:,
        details: { "error_class" => error_class, "message" => message, "context" => context } }
    end
  end
end
