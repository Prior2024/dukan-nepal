from sqlmodel import create_engine, SQLModel, Session
from .config import settings

# Create engine
engine = create_engine(settings.DATABASE_URL, echo=False, pool_pre_ping=True)

def init_db():
    SQLModel.metadata.create_all(engine)

def get_session():
    with Session(engine) as session:
        yield session