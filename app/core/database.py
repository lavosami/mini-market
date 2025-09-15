from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import declarative_base, sessionmaker

# Replace with your actual database URL
DATABASE_URL = "postgresql+asyncpg://user:password@host:5432/database"

engine = create_async_engine(DATABASE_URL, echo=True)
Base = declarative_base()
async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)


async def get_db_session():
    """Dependency to provide a database session."""
    async with async_session() as session:
        yield session
