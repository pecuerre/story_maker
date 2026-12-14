module UniverseBackup
  # Runs a backup read against one consistent database snapshot.
  #
  # SQLite in WAL mode serves a transaction's reads from the snapshot taken at
  # the first SELECT, so a writer committing part-way through an archive cannot
  # make its tables, joins, and projection describe two different moments. An
  # existing transaction already provides its snapshot and is joined rather than
  # replaced.
  module Snapshot
    module_function

    def read(&block)
      connection = ApplicationRecord.connection
      return yield if connection.transaction_open?

      ApplicationRecord.transaction(requires_new: false, &block)
    end
  end
end
