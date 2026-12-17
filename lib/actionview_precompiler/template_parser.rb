require "action_view"

module ActionviewPrecompiler
  class TemplateParser
    attr_reader :filename, :basename, :handler

    class FakeTemplate
      def identifier
        "fake_template"
      end

      def type
        nil
      end

      def format
        nil
      end
    end

    def initialize(filename)
      @filename = filename
      @basename = File.basename(filename)
      handler_ext = @basename.split(".").last
      @handler = HANDLERS_FOR_EXTENSION[handler_ext]
    end

    def strict_locals?
      return false unless ActionView::Template.method_defined?(:strict_locals?)
      return false unless source.include?("locals:")

      ActionView::Template.new(source, @filename, @handler, locals: []).strict_locals?
    end

    def render_calls
      src = source
      if src.include?("render")
        compiled_source = @handler.call(FakeTemplate.new, src)
        compiled_source = "def _template; #{compiled_source}; end"
        RenderParser.new(compiled_source, @filename).render_calls
      else
        []
      end
    end

    private

    def source
      @source ||= File.read(@filename)
    end
  end
end
