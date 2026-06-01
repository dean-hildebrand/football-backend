module FixtureHelpers
  def load_api_fixture(name)
    JSON.parse(Rails.root.join("spec/fixtures/api/#{name}").read)
  end
end
