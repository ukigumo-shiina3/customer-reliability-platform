# Measures what each page asks for, against many times the demo data. Run with bin/measure.
class Performance
  RUNS = 5
  CUSTOMER_RECORDS = [ CustomerSource, Event, DailyUsage, Inquiry, Issue ].freeze
  DOCUMENTS = Rails.root.join("../web/src/gql/graphql.ts")

  def initialize
    raise "Only for its own database" unless Rails.env.local? && ApplicationRecord.connection_db_config.database.end_with?("_performance")

    @organization = Organization.find_by!(name: Demo::Loader::EVALUATED)
    @admin = @organization.memberships.admin.first
  end

  # Copies every customer with their records, so that the mix stays the same.
  def grow!(times)
    originals = @organization.customer_accounts.to_a
    (1...times).each do |copy|
      ApplicationRecord.transaction do
        ids = originals.to_h do |original|
          customer = original.dup.tap { |twin| twin.update!(external_id: "#{original.external_id}-#{copy}", name: "#{original.name} #{copy}") }
          [ original.id, customer.id ]
        end
        CUSTOMER_RECORDS.each { |model| copy_records(model, ids, copy) }
      end
    end
    ApplicationRecord.connection.execute("ANALYZE customer_accounts, customer_sources, events, daily_usages, inquiries, issues")
  end

  def sizes
    CUSTOMER_RECORDS.excluding(CustomerSource).prepend(CustomerAccount).to_h { |model| [ model.table_name, model.where(organization: @organization).count ] }
  end

  Result = Data.define(:name, :milliseconds, :queries)

  def results
    documents.map { |name, query| measure(name, query) }.sort_by { |result| -result.milliseconds }
  end

  private

  def copy_records(model, ids, copy)
    names = model.column_names - %w[id]
    values = names.map do |name|
      case name
      when "customer_account_id" then "ids.new_id"
      when "external_id", "request_id" then "records.#{name} || '-#{Integer(copy)}'"
      else "records.#{name}"
      end
    end
    pairs = ids.map { |old, new| "(#{Integer(old)}, #{Integer(new)})" }.join(", ")
    model.connection.execute(<<~SQL)
      INSERT INTO #{model.table_name} (#{names.join(", ")})
      SELECT #{values.join(", ")} FROM #{model.table_name} records JOIN (VALUES #{pairs}) ids (old_id, new_id) ON ids.old_id = records.customer_account_id
    SQL
  end

  # What the pages really send.
  def documents
    DOCUMENTS.read.scan(/new TypedDocumentString\(`\s*(query (\w+).*?)`/m).filter_map do |query, name|
      [ name, query ] unless name == "RequesterInquiry"
    end
  end

  # The typical time of several runs. The first one only warms up.
  def measure(name, query)
    queries = 0
    count = ->(*, payload) { queries += 1 unless payload[:cached] || payload[:name] == "SCHEMA" }
    ActiveSupport::Notifications.subscribed(count, "sql.active_record") { execute(name, query) }
    times = Array.new(RUNS) { milliseconds { execute(name, query) } }
    Result.new(name:, milliseconds: times.sort[RUNS / 2], queries:)
  end

  def milliseconds
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :float_millisecond)
    yield
    Process.clock_gettime(Process::CLOCK_MONOTONIC, :float_millisecond) - started
  end

  def execute(name, query)
    result = CrpSchema.execute(query, variables: variables(name), context: { membership: Membership.find(@admin.id) })
    raise "#{name}: #{result["errors"]}" if result["errors"]
  end

  def variables(name)
    organization = @organization
    case name
    when "Customer", "CustomerName" then { "id" => organization.customer_accounts.first.id }
    when "Inquiry", "ArticleSource" then { "id" => name == "Inquiry" ? organization.inquiries.last.id : organization.investigations.concluded.first.id }
    when "Issue" then { "id" => organization.issues.first.id }
    when "Investigation" then { "id" => organization.investigations.first.id }
    when "Article" then { "id" => organization.articles.first.id }
    when "Improvement" then { "id" => organization.improvements.first.id }
    when "ErrorGroup" then { "key" => CrpSchema.execute("{ errorGroups { key } }", context: { membership: @admin }).dig("data", "errorGroups", 0, "key") }
    when "RequestTrace" then { "id" => organization.inquiries.where.not(request_id: nil).pick(:request_id) }
    when "Search" then { "term" => "休日" }
    else {}
    end
  end
end
