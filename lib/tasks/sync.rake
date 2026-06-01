namespace :sync do
  desc "Full sync for given competition codes (default: PL)"
  task :all, [ :codes ] => :environment do |_t, args|
    codes    = (args[:codes] || "PL").split
    failures = []

    codes.each do |code|
      puts "Syncing #{code}..."

      begin
        Sync::Leagues.call(code)
        Sync::Teams.call(code)

        # Per-team squad sync, throttled for the 10 req/min free tier.
        League.find_by!(code: code).teams.find_each do |team|
          begin
            Sync::Players.call(team)
          rescue FootballDataClient::Error => e
            failures << "#{code}/#{team.tla || team.name}: #{e.class.name.demodulize} — #{e.message}"
            warn "  ! squad for #{team.name} failed: #{e.class.name.demodulize}"
          end
          sleep 7 # ~8.5 req/min
        end

        Sync::Standings.call(code)
        puts "  done: #{code}"
      rescue FootballDataClient::RateLimitError => e
        failures << "#{code}: rate limited — #{e.message}"
        warn "  ! #{code} aborted: rate limited (retry later)"
      rescue FootballDataClient::TimeoutError, FootballDataClient::ConnectionError => e
        failures << "#{code}: upstream unavailable — #{e.message}"
        warn "  ! #{code} aborted: upstream unavailable"
      rescue FootballDataClient::NotFoundError => e
        failures << "#{code}: not found — #{e.message}"
        warn "  ! #{code} aborted: not found (check the competition code)"
      rescue FootballDataClient::Error => e
        failures << "#{code}: #{e.message}"
        warn "  ! #{code} aborted: #{e.message}"
      end
    end

    if failures.any?
      warn "\nSync finished with #{failures.size} failure(s):"
      failures.each { |f| warn "  - #{f}" }
      abort
    end
  end
end
