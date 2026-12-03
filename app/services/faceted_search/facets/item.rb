module FacetedSearch
  class Facets::Item < Facets::DefaultList
    attr_reader :item

    def initialize(name, params, facets, options)
      @name = name
      @params = params
      @facets = facets
      @options = options
      @item = options[:item]
    end

    def title
      item.to_s
    end

    # Chargées une seule fois : any? et each dans les partials ne relancent pas de requête
    def values
      @values ||= item.options.in_use.load
    end

    def find_by
      :slug
    end

    # Semi-jointure (WHERE id IN (sous-requête)) plutôt qu'une jointure :
    # les lignes ne sont pas multipliées, pas besoin de DISTINCT ni d'alias de tables
    # pour combiner plusieurs items.
    # SELECT ... WHERE actors.id IN (
    #   SELECT structure_values.about_id FROM structure_values
    #   INNER JOIN structure_options_values ... INNER JOIN structure_options ...
    #   WHERE structure_values.about_type = 'Actor' AND structure_options.slug IN (...)
    # )
    def add_scope(scope)
      return scope if params_array.blank?
      model = scope.all.klass
      ids = Structure::Value.joins(:options)
                            .where(about_type: model.name, structure_options: { slug: params_array })
                            .select(:about_id)
      scope.where(id: ids)
    end
  end
end
