namespace :sync do
  desc "Full sync for given competition codes (default: PL)"
  task :all, [ :codes ] => :environment do |_t, args|
    codes = (args[:codes] || "PL").split

    codes.each do |code|
      puts "Syncing #{code}..."
      Sync::Leagues.call(code)
      Sync::Teams.call(code)

      # Per-team squad sync, throttled for the 10 req/min free tier.
      League.find_by!(code: code).teams.find_each do |team|
        Sync::Players.call(team)
        sleep 7 # ~8.5 req/min
      end

      Sync::Standings.call(code)
      puts "  done: #{code}"
    end
  end
end
