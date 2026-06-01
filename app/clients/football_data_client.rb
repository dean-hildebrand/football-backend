class FootballDataClient
  class Error < StandardError; end
  class RateLimitError < Error; end
  class NotFoundError < Error; end
  class TimeoutError < Error; end
  class ConnectionError < Error; end

  BASE_URL = "https://api.football-data.org/v4/".freeze

  def initialize(token: Rails.application.credentials.football_data_token)
    @token = token
    raise Error, "Missing FOOTBALL_DATA_TOKEN" if @token.blank?
  end

  def competition(code)
    get("competitions/#{code}")
  end

  def teams(external_id)
    get("competitions/#{external_id}/teams")
  end

  def team(external_id)
    get("teams/#{external_id}")
  end

  def standings(code)
    get("competitions/#{code}/standings")
  end

  private

  def get(path)
    response = connection.get(path)

    case response.status
    when 200 then response.body
    when 404 then raise NotFoundError, "Not found: #{path}"
    when 429 then raise RateLimitError, "Rate limited on #{path}"
    else
      raise Error, "football-data #{response.status}: #{response.body}"
    end
  rescue Faraday::TimeoutError => e
    raise TimeoutError, "Timed out calling #{path}: #{e.message}"
  rescue Faraday::ConnectionFailed => e
    raise ConnectionError, "Could not reach football-data for #{path}: #{e.message}"
  end

  def connection
    @connection ||= Faraday.new(url: BASE_URL) do |f|
      f.headers["X-Auth-Token"] = @token
      f.request :retry, max: 2,
                interval: 1,
                retry_statuses: [ 429 ],
                methods: [ :get ]
      f.response :json, content_type: /\bjson$/
      f.adapter Faraday.default_adapter
    end
  end
end
