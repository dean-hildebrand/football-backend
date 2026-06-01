class PlayerSerializer
  def initialize(player)
    @player = player
  end

  def self.collection(players)
    players.map { |p| new(p).as_json }
  end

  def as_json(*)
    {
      id:          @player.id,
      name:        @player.name,
      position:    @player.position,
      nationality: @player.nationality,
      age:         @player.age,
      team_id:     @player.team_id
    }
  end
end
