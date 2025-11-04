class Entry < ApplicationRecord
  belongs_to :user

  validates :journal_entry, presence: true
end
