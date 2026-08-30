class CreateCoreSchema < ActiveRecord::Migration[8.1]
  def change
    enable_extension "pgcrypto" unless extension_enabled?("pgcrypto")
    enable_extension "vector" unless extension_enabled?("vector")

    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.timestamps
    end
    add_index :organizations, :slug, unique: true

    create_table :users do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, null: false, default: 0
      t.timestamps
    end
    add_index :users, :email, unique: true
    add_index :users, [ :organization_id, :email ]

    create_table :conversations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.string :title, null: false, default: "New conversation"
      t.integer :status, null: false, default: 0
      t.text :summary
      t.timestamps
    end
    add_index :conversations, [ :organization_id, :user_id ]

    create_table :messages do |t|
      t.references :conversation, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.integer :role, null: false, default: 0
      t.text :content, null: false
      t.jsonb :tool_calls, null: false, default: []
      t.string :turn_id
      t.timestamps
    end
    add_index :messages, [ :conversation_id, :created_at ]
    add_index :messages, :turn_id

    create_table :products do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :price_cents, null: false, default: 0
      t.string :sku
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :products, [ :organization_id, :sku ], unique: true

    create_table :orders do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.integer :total_cents, null: false, default: 0
      t.jsonb :line_items, null: false, default: []
      t.timestamps
    end
    add_index :orders, [ :organization_id, :user_id ]

    create_table :payments do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.integer :amount_cents, null: false
      t.integer :status, null: false, default: 0
      t.string :provider_reference
      t.timestamps
    end

    create_table :subscriptions do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :plan, null: false, default: "free"
      t.integer :status, null: false, default: 0
      t.jsonb :entitlements, null: false, default: []
      t.datetime :current_period_end
      t.timestamps
    end

    create_table :audit_logs do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :actor_type, null: false
      t.bigint :actor_id
      t.string :action, null: false
      t.jsonb :params, null: false, default: {}
      t.jsonb :result, null: false, default: {}
      t.string :turn_id
      t.timestamps
    end
    add_index :audit_logs, [ :organization_id, :created_at ]
    add_index :audit_logs, :turn_id

    execute <<~SQL
      CREATE SCHEMA IF NOT EXISTS ai_rag;
      CREATE TABLE IF NOT EXISTS ai_rag.document_chunks (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        organization_id BIGINT NOT NULL REFERENCES organizations(id),
        document_id UUID NOT NULL,
        content TEXT NOT NULL,
        embedding vector(1536),
        metadata JSONB DEFAULT '{}',
        created_at TIMESTAMPTZ DEFAULT NOW()
      );
      CREATE INDEX IF NOT EXISTS idx_document_chunks_org ON ai_rag.document_chunks (organization_id);
    SQL
  end
end
