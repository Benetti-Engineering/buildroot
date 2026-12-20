################################################################################
#
# synaptics-astra-tools
#
################################################################################

# scarthgap_6.12_v2.7.0
HOST_SYNAPTICS_ASTRA_TOOLS_VERSION = 1dbfeec965544b0743bba781dca3c244075577a3
HOST_SYNAPTICS_ASTRA_TOOLS_SITE = \
	$(call github,synaptics-astra,build,$(HOST_SYNAPTICS_ASTRA_TOOLS_VERSION))
HOST_SYNAPTICS_ASTRA_TOOLS_LICENSE = PROPRIETARY
HOST_SYNAPTICS_ASTRA_TOOLS_REDISTRIBUTE = NO

# The development keys used to sign the images are released in a
# separate repository.
HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_VERSION = 4168f1f1f96e2f585ffe9774f62b7fa39dc74372
HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_SOURCE = \
	synaptics-astra-security-$(HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_VERSION).tar.gz
HOST_SYNAPTICS_ASTRA_TOOLS_EXTRA_DOWNLOADS = \
	$(call github,synaptics-astra,security,$(HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_VERSION))/$(HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_SOURCE)

define HOST_SYNAPTICS_ASTRA_TOOLS_EXTRACT_KEYS
	mkdir -p $(@D)/security
	$(call suitable-extractor,$(HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_SOURCE)) \
		$(HOST_SYNAPTICS_ASTRA_TOOLS_DL_DIR)/$(HOST_SYNAPTICS_ASTRA_TOOLS_KEYS_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/security $(TAR_OPTIONS) -
endef
HOST_SYNAPTICS_ASTRA_TOOLS_POST_EXTRACT_HOOKS += HOST_SYNAPTICS_ASTRA_TOOLS_EXTRACT_KEYS

# gen_x_secure_image expects to find its helpers next to it, so
# everything is installed in a directory of its own.
HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR = $(HOST_DIR)/share/synaptics-astra

define HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_CMDS
	$(foreach f,gen_x_secure_image in_extras.py crc_calc.py, \
		$(INSTALL) -D -m 0755 $(@D)/tools/bin/$(f) \
			$(HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR)/tools/$(f)
	)
	$(INSTALL) -D -m 0755 $(@D)/tools/lib/sec_tools/bin/genx_img_v3 \
		$(HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR)/tools/genx_img_v3
	rm -rf $(HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR)/keys
	mkdir -p $(HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR)/keys
	cp -dpfr $(@D)/security/keys/chip/* \
		$(HOST_SYNAPTICS_ASTRA_TOOLS_INSTALL_DIR)/keys/
endef

$(eval $(host-generic-package))
