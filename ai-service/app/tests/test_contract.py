"""Contract tests ensuring AI service isolation."""

import os


def test_no_business_db_credentials_in_env_example():
    env_path = os.path.join(os.path.dirname(__file__), "..", ".env.example")
    with open(env_path) as f:
        content = f.read()
    assert "chatbot_password" not in content
    assert "RAG_DATABASE_URL" in content


def test_tool_whitelist():
    from app.tools.dispatch import TOOL_WHITELIST

    assert "search_products" in TOOL_WHITELIST
    assert "create_order" in TOOL_WHITELIST
