local GLSLCapabilities = require("modules/graphics/glslCapabilities")

describe("GLSL capability checks", function()
	it("downlevels GLSL 4.3 shaders that do not use 4.3-only features", function()
		local source = "#version 430 core\nvoid main() {}"
		local shaderParams = { fragment = source }
		local adapted = GLSLCapabilities.PrepareShader(shaderParams, 410)

		assert.are.equal("#version 410 core\nvoid main() {}", adapted.fragment)
		assert.are.equal(source, shaderParams.fragment)
	end)

	it("rejects shader versions that cannot be safely downleveled", function()
		local adapted, unsupported = GLSLCapabilities.PrepareShader({ fragment = "#version 430 core" }, 330)
		assert.is_nil(adapted)
		assert.are.equal("GLSL 430", unsupported)
	end)

	it("rejects compute shaders when the driver has no compute extension", function()
		local adapted, unsupported = GLSLCapabilities.PrepareShader({ compute = "void main() {}" }, 410, function()
			return false
		end)
		assert.is_nil(adapted)
		assert.are.equal("compute shaders", unsupported)
	end)

	it("rejects storage buffers when the driver has no storage-buffer extension", function()
		local adapted, unsupported = GLSLCapabilities.PrepareShader(
			{
				vertex = "layout(std430, binding = 0) readonly buffer TransformBuffer { vec4 data[]; };",
			},
			410,
			function()
				return false
			end
		)
		assert.is_nil(adapted)
		assert.are.equal("shader storage buffer objects", unsupported)
	end)

	it("allows supported extensions and GLSL 4.3 drivers", function()
		local hasExtension = function(extension)
			return extension == "GL_ARB_shader_storage_buffer_object"
		end
		assert.is_not_nil(GLSLCapabilities.PrepareShader({
			vertex = "layout(std430, binding = 0) readonly buffer TransformBuffer { vec4 data[]; };",
		}, 410, hasExtension))
		assert.is_not_nil(GLSLCapabilities.PrepareShader({ compute = "void main() {}" }, 430))
	end)
end)
