local Path = require(script.Parent.Path)

return function()
	local p = Path.new({ Vector3.new(0, 0, 0), Vector3.new(10, 0, 0), Vector3.new(10, 0, 10) })
	assert(p.length == 20, "length")
	assert(p:positionAt(5) == Vector3.new(5, 0, 0), "positionAt(5)")
	assert(p:positionAt(15) == Vector3.new(10, 0, 5), "positionAt(15)")
	assert(p:positionAt(-3) == Vector3.new(0, 0, 0), "clamp low")
	assert(p:positionAt(99) == Vector3.new(10, 0, 10), "clamp high")
end
