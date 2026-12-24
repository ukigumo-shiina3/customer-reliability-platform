module Ingestion
  class CustomerDelivery < Delivery
    RESOURCE = "customers"
    ITEM = CustomerItem

    # Deliveries can arrive out of order, so an older state never replaces a newer one.
    UPDATE_IF_NEWER = Arel.sql(<<~SQL.squish)
      name = EXCLUDED.name, plan = EXCLUDED.plan, contract_started_on = EXCLUDED.contract_started_on,
      features = EXCLUDED.features, settings = EXCLUDED.settings,
      source_updated_at = EXCLUDED.source_updated_at, updated_at = EXCLUDED.updated_at
      WHERE customer_accounts.source_updated_at < EXCLUDED.source_updated_at
    SQL

    private

    def store(items)
      latest = items.map(&:last).group_by(&:external_id).sort
        .map { |_, versions| versions.max_by(&:source_updated_at) }
      return 0 if latest.empty?

      updated = CustomerAccount.upsert_all(
        latest.map { |item| item.attributes.merge(organization_id:) },
        unique_by: %i[organization_id external_id], on_duplicate: UPDATE_IF_NEWER, returning: :id
      ).rows.flatten
      link_to_source(updated) if updated.any?
      updated.size
    end
  end
end
