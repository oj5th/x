module ShiftCare
  class SearchService
    def initialize(repository)
      @repository = repository
    end

    def search_by(field, query)
      @repository.find_by_field(field.to_sym, query)
    end
  end
end
