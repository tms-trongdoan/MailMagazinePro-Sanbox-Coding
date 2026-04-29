# frozen_string_literal: true

# Plugin Registry Safe-Load for Demo Host
# 
# This initializer dynamically loads plugins from the `plugins/` directory.
# If a plugin fails to load, it is caught and the plugin is considered disabled,
# allowing the main host to continue running.

Rails.application.config.after_initialize do
  plugin_dir = Rails.root.join("plugins")
  
  # A registry to keep track of loaded plugins
  DemoPluginRegistry = {}
  
  if Dir.exist?(plugin_dir)
    Dir.glob(plugin_dir.join("*")).each do |plugin_path|
      next unless File.directory?(plugin_path)
      
      gem_slug = File.basename(plugin_path)
      
      begin
        Rails.logger.info("[PluginLoader] Attempting to load plugin: #{gem_slug}")
        
        # In a real engine/plugin scenario, we might add app/ directories to the load path
        # ActiveSupport::Dependencies.autoload_paths += Dir[File.join(plugin_path, "app", "*")]
        
        # Load the main entry point if provided
        init_file = File.join(plugin_path, "init.rb")
        if File.exist?(init_file)
          require init_file
        end
        
        DemoPluginRegistry[gem_slug] = { status: :loaded, path: plugin_path }
        Rails.logger.info("[PluginLoader] Successfully loaded plugin: #{gem_slug}")
      rescue Exception => e # rubocop:disable Lint/RescueException
        # Rescue Exception to catch SyntaxError, LoadError, etc. and prevent host crash
        Rails.logger.error("[PluginLoader] Failed to load plugin #{gem_slug}: #{e.message}")
        Rails.logger.error(e.backtrace.join("\n"))
        
        DemoPluginRegistry[gem_slug] = { status: :disabled, error: e.message }
      end
    end
  end
end
