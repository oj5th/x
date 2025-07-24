module ShiftCare
  class DuplicateEmailService
    def initialize(repository)
      @repository = repository
    end

    def find_duplicates
      @repository.group_by_email.select { |_email, clients| clients.size > 1 }
    end
  end
end
