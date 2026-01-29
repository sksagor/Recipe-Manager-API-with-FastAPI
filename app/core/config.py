from pydantic_settings import BaseSettings
from dotenv import load_dotenv

load_dotenv()

class Settings(BaseSettings):
    API_V1_STR: str = "/api/v1"
    PROJECT_NAME: str = "Recipe Manager API"
    DEBUG: bool = False
    
    # Database settings
    DATABASE_URL: str = "sqlite:///./data/recipes.db"
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()
