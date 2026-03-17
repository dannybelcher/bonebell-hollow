class_name SeedData
extends ItemData

var grows_into: String
var grow_time: float
var season: String
var region: String
var growth_stages: int

static func from_dict(data: Dictionary) -> SeedData:
	var seed = SeedData.new()
	seed._parse_base(data)
	seed.grows_into    = data.get("grows_into", "")
	seed.grow_time     = data.get("grow_time", 120.0)
	seed.season        = data.get("season", "any")
	seed.region        = data.get("region", "any")
	seed.growth_stages = data.get("growth_stages", 4)
	return seed
