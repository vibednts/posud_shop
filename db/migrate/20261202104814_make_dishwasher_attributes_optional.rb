class MakeDishwasherAttributesOptional < ActiveRecord::Migration[8.1]
  COLUMNS = %i[width_cm installation capacity_sets energy_class
               noise_db programs_count warranty_months].freeze

  def up
    COLUMNS.each do |col|
      change_column_null :products, col, true
      change_column_default :products, col, nil
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
