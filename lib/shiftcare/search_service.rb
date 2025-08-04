module ShiftCare
  class SearchService
    def initialize(repository)
      @repository = repository
    end

    def search_by(field, query)
      @repository.find_by_field(field.to_sym, query)
    end

    def search_multiple(fields_with_queries)
      @repository.find_by_fields(fields_with_queries)
    end
  end
end