module ShiftCare
  class ClientCrudService
    def initialize(repository)
      @repository = repository
    end

    def add_client(attributes)
      @repository.add(attributes)
    end

    def edit_client(id, new_attributes)
      @repository.edit(id, new_attributes)
    end

    def delete_client(id)
      @repository.delete(id)
    end
  end
end