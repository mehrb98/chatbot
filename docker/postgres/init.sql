-- Enable pgvector and create isolated RAG schema for AI service
CREATE EXTENSION IF NOT EXISTS vector;

CREATE SCHEMA IF NOT EXISTS ai_rag;

CREATE ROLE ai_service WITH LOGIN PASSWORD 'ai_service_password';
GRANT USAGE ON SCHEMA ai_rag TO ai_service;
ALTER DEFAULT PRIVILEGES IN SCHEMA ai_rag GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ai_service;

-- Business schema access is intentionally NOT granted to ai_service
