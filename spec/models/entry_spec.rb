require 'rails_helper'

RSpec.describe Entry, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
  end

  # We haven't added this validation yet,
  # but this is where you would test it.
  describe 'validations' do
    # it { should validate_presence_of(:entry) }
  end
end