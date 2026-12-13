local shaderStages = { "vertex", "tcs", "tes", "geometry", "fragment", "compute" }

local function supportsFeature(glslVersionNum, hasExtension, minimumVersion, extension)
	return (glslVersionNum or 0) >= minimumVersion or (hasExtension and hasExtension(extension) == true)
end

local function PrepareShader(shaderParams, glslVersionNum, hasExtension)
	local usesComputeShader = false
	local usesShaderStorageBuffer = false
	local requiredVersion

	for _, stage in ipairs(shaderStages) do
		local source = shaderParams[stage]
		if source then
			requiredVersion = math.max(requiredVersion or 0, tonumber(source:match("#version%s+(%d+)")) or 0)
			usesComputeShader = usesComputeShader or stage == "compute"
			usesShaderStorageBuffer = usesShaderStorageBuffer
				or source:find("GL_ARB_shader_storage_buffer_object", 1, true) ~= nil
				or source:match("%f[%a]buffer%s+[%a_][%w_]*%s*{") ~= nil
		end
	end
	if usesComputeShader and not supportsFeature(glslVersionNum, hasExtension, 430, "GL_ARB_compute_shader") then
		return nil, "compute shaders"
	end
	if
		usesShaderStorageBuffer
		and not supportsFeature(glslVersionNum, hasExtension, 430, "GL_ARB_shader_storage_buffer_object")
	then
		return nil, "shader storage buffer objects"
	end

	if glslVersionNum and requiredVersion > glslVersionNum then
		if requiredVersion ~= 430 or glslVersionNum < 410 or usesComputeShader or usesShaderStorageBuffer then
			return nil, "GLSL " .. requiredVersion
		end

		local adaptedParams = {}
		for key, value in pairs(shaderParams) do
			adaptedParams[key] = value
		end
		for _, stage in ipairs(shaderStages) do
			local source = adaptedParams[stage]
			if source then
				adaptedParams[stage] = source:gsub("#version%s+430", "#version " .. glslVersionNum, 1)
			end
		end
		return adaptedParams
	end
	return shaderParams
end

return {
	PrepareShader = PrepareShader,
}
