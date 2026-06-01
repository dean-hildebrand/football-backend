class TeamSerializer
  def initialize(team)
    @team = team
  end

  def self.collection(teams)
    teams.map { |t| new(t).as_json }
  end

  def as_json(*)
    {
      id:         @team.id,
      name:       @team.name,
      short_name: @team.short_name,
      tla:        @team.tla,
      crest_url:  @team.crest_url,
      venue:      @team.venue,
      founded:    @team.founded,
      league_id:  @team.league_id
    }
  end
end
