class LeagueSerializer
  def initialize(league)
    @league = league
  end

  def self.collection(leagues)
    leagues.map { |l| new(l).as_json }
  end

  def as_json(*)
    {
      id:         @league.id,
      name:       @league.name,
      code:       @league.code,
      country:    @league.country,
      emblem_url: @league.emblem_url,
      updated_at: @league.last_synced_at
    }
  end
end
