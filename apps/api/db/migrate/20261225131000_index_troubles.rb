class IndexTroubles < ActiveRecord::Migration[8.1]
  # Troubles are few among the events, and several pages look for them. See Event.troubles.
  def change
    add_index :events, [ :organization_id, :occurred_at ], name: "index_events_on_troubles",
      where: "kind = 'error' OR (kind = 'batch_finished' AND details->>'status' = 'failed')"
  end
end
