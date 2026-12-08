extends TestSuite


func requires_editor() -> bool:
	return true


func test_proxy() -> void:
	var importer := MHProxyImporter.new()

	var saver := TestResourceSaver.new()
	ResourceSaver.add_resource_format_saver(saver, true)

	var error := importer._import(
		"res://characters/visuals/make_human/items/eyebrows/eyebrow001/eyebrow001.mhclo",
		"",
		{ },
		[],
		[],
	)
	assert_eq(error, OK)

	var proxy := saver.resource as MHProxy
	assert(proxy.geometry)
	assert(proxy.material)
	assert_eq(proxy.ref_a.size(), 124)
	assert_eq(proxy.weights.size(), 124)
	assert_eq(proxy.offsets.size(), 124)
	assert_eq(proxy.delete_verts.size(), 0)


func test_single_index() -> void:
	var importer := MHProxyImporter.new()

	var saver := TestResourceSaver.new()
	ResourceSaver.add_resource_format_saver(saver, true)

	var error := importer._import(
		"res://characters/visuals/make_human/items/eyelashes/eyelashes01/eyelashes01.mhclo",
		"",
		{ },
		[],
		[],
	)
	assert_eq(error, OK)

	var proxy := saver.resource as MHProxy
	assert(proxy.geometry)
	assert(proxy.material)
	assert_eq(proxy.ref_a.size(), 250)
	assert_eq(proxy.weights.size(), 250)
	assert_eq(
		proxy.weights[0],
		Vector3(1.0, 0.0, 0.0),
		"single-index mappings give the referenced body vertex full weight",
	)
	assert_eq(proxy.offsets[0], Vector3.ZERO)


func test_delete_verts() -> void:
	var importer := MHProxyImporter.new()

	var saver := TestResourceSaver.new()
	ResourceSaver.add_resource_format_saver(saver, true)

	var error := importer._import(
		"res://characters/visuals/make_human/items/clothes/female_elegantsuit01/female_elegantsuit01.mhclo",
		"",
		{ },
		[],
		[],
	)
	assert_eq(error, OK)

	var proxy := saver.resource as MHProxy
	assert(proxy.geometry)
	assert(proxy.material)
	assert_eq(proxy.ref_a.size(), 2205)
	assert_eq(proxy.delete_verts.size(), 214)


func test_shear_references() -> void:
	var importer := MHProxyImporter.new()

	var saver := TestResourceSaver.new()
	ResourceSaver.add_resource_format_saver(saver, true)

	var error := importer._import(
		"res://characters/visuals/make_human/items/jewelry/elvs_f_earring_array1_l/elvs_f_earring_array1_l.mhclo",
		"",
		{ },
		[],
		[],
	)
	assert_eq(error, OK)

	var proxy := saver.resource as MHProxy
	assert(proxy.x_scale and proxy.y_scale and proxy.z_scale)
	assert_eq(
		Vector2i(proxy.x_scale.min_vertex, proxy.x_scale.max_vertex),
		Vector2i(11998, 5399),
		"the left shear set takes precedence over the right set",
	)
	assert_approx_eq(
		Vector3(proxy.x_scale.factor, proxy.y_scale.factor, proxy.z_scale.factor),
		Vector3(-1.3980, 2.2028, 1.8441),
		1e-6,
		"shear factors should use signed source coordinate differences",
	)
