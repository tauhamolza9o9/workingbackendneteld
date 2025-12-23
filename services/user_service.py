# app/services/user_service.py

from sqlalchemy.orm import Session
from models.user import User
from core.exceptions import AppException

def get_user_by_id(db: Session, user_id: int) -> User:
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise AppException("User not found", 404)
    return user
