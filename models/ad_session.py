from sqlalchemy import Column, Integer, String, DateTime, Boolean, ForeignKey
from sqlalchemy.sql import func
from app.database import Base

class AdSession(Base):
    __tablename__ = "ad_sessions"

    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"), index=True)
    session_id = Column(String(64), unique=True, index=True)
    started_at = Column(DateTime(timezone=True), server_default=func.now())
    completed = Column(Boolean, default=False)
