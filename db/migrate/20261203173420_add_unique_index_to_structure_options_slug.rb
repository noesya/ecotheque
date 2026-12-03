class AddUniqueIndexToStructureOptionsSlug < ActiveRecord::Migration[8.1]
  # L'unicité des slugs (concern Slugged) n'était garantie que par une validation Rails.
  # La facette Item filtre les options par slug : l'index le garantit en base et sert la sous-requête.
  # Échoue s'il existe déjà des doublons :
  # SELECT slug, COUNT(*) FROM structure_options GROUP BY slug HAVING COUNT(*) > 1;
  def change
    add_index :structure_options, :slug, unique: true
  end
end
