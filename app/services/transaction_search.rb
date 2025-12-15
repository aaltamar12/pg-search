class TransactionSearch
  def initialize(workspace)
    @workspace = workspace
  end

  def search(query, limit: 25, page: 1)
    return TesoteTransaction.none if query.blank?

    offset = (page - 1) * limit
    sanitized = ActiveRecord::Base.sanitize_sql_array([query])

    results = ActiveRecord::Base.connection.exec_query(
      "SELECT * FROM search_transactions($1, $2, $3, $4)",
      "TransactionSearch",
      [@workspace.id, sanitized, limit, offset]
    )

    {
      results: results.map { |r| build_result(r) },
      total: count_results(sanitized),
      page: page,
      per_page: limit
    }
  end

  private

  def build_result(row)
    {
      id: row["id"],
      description: row["description"],
      amount_cents: row["amount_cents"].to_i,
      occurred_at: row["occurred_at"],
      rank: row["rank"].to_f,
      headline: row["headline"]
    }
  end

  def count_results(query)
    ActiveRecord::Base.connection.select_value(
      "SELECT COUNT(*) FROM tesote_transactions WHERE workspace_id = $1 AND search_vector_generated @@ plainto_tsquery('english', $2)",
      nil,
      [@workspace.id, query]
    ).to_i
  end
end
