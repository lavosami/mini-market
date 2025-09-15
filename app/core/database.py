from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import declarative_base, sessionmaker
import os

# DATABASE_URL берём из окружения (docker-compose прокидывает его в сервис app)
# Локальный дефолт для разработки: localhost
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+asyncpg://user:password@localhost:5432/database",
)

# Можно управлять подробным логированием SQL через переменную окружения DEBUG_SQL=1
echo_sql = os.getenv("DEBUG_SQL", "0") in {"1", "true", "True"}

engine = create_async_engine(DATABASE_URL, echo=echo_sql)
Base = declarative_base()
async_session = sessionmaker(bind=engine, class_=AsyncSession, expire_on_commit=False)


async def get_db_session():
    """Зависимость FastAPI: отдаёт асинхронную сессию SQLAlchemy."""
    async with async_session() as session:
        yield session
