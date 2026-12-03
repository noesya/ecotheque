# Brevo IPs
Rack::Attack.safelist_ip("1.179.112.0/20")
Rack::Attack.safelist_ip("172.246.240.0/20")

# Pages filtrées des annuaires (facettes) : chaque combinaison de filtres est une URL distincte
# et lance plusieurs requêtes SQL. Le vrai Googlebot respecte robots.txt et ne les visite pas.
FACETED_REQUEST = ->(req) { req.query_string.include?('facets') }

# Google Bots
# Le User-Agent se falsifie facilement : la liste blanche ne couvre pas les pages filtrées.
Rack::Attack.safelist("Google Bots UA") do |req|
  user_agent = req.user_agent.to_s.downcase
  next false if FACETED_REQUEST.call(req)
  user_agent.include?('googlebot') ||
  user_agent.include?('google-') ||
  user_agent.include?('storebot-google')
end

# Always allow requests to assets
Rack::Attack.safelist('allow assets') { |req| req.path.start_with?('/assets') }
Rack::Attack.safelist('allow ActiveStorage') { |req| req.path.start_with?('/rails/active_storage') }

# Combinaisons de filtres trop longues : réponse immédiate, sans passer par Rails ni la base.
# Au-delà de FacetedSearch::Facets.max_selected_values (10), ce ne sont plus des humains :
# les liens des facettes ne permettent pas d'aller plus loin.
# La recherche par nom et le tri ne sont pas comptés.
Rack::Attack.blocklist("Too many facet values") do |req|
  next false unless FACETED_REQUEST.call(req)
  facets = begin
    Rack::Utils.parse_nested_query(req.query_string)['facets']
  rescue StandardError
    nil
  end
  FacetedSearch::Facets.too_many_selected_values?(facets, except: [:name, :order_by])
end

Rack::Attack.blocklisted_responder = lambda do |request|
  [400, { 'content-type' => 'text/plain; charset=utf-8' }, ["Trop de filtres sélectionnés.\n"]]
end

# Limit requests by IP address
Rack::Attack.throttle("Per minute", limit: 25, period: 1.minute) { |req|
  req.ip
}
Rack::Attack.throttle("Per hour", limit: 5_000, period: 1.hour) { |req|
  req.ip
}
Rack::Attack.throttle("Per day", limit: 80_000, period: 1.day) { |req|
  req.ip
}
