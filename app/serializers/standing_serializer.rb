class StandingSerializer
  def initialize(standing)
    @standing = standing
  end

  def self.collection(standings)
    standings.map { |s| new(s).as_json }
  end

  def as_json(*)
    {
      position:      @standing.position,
      played:        @standing.played,
      won:           @standing.won,
      draw:          @standing.draw,
      lost:          @standing.lost,
      points:        @standing.points,
      goals_for:     @standing.goals_for,
      goals_against: @standing.goals_against,
      team: {
        id:        @standing.team.id,
        name:      @standing.team.name,
        tla:       @standing.team.tla,
        crest_url: @standing.team.crest_url
      }
    }
  end
end
