"""
In-app notification helpers.
"""
import logging
import uuid
from datetime import datetime

from sqlalchemy.orm import Session

from models import InAppNotification

logger = logging.getLogger(__name__)


def create_in_app_notification(
    db: Session,
    user_id: str,
    title: str,
    message: str,
    notification_type: str = "general",
    related_entity_id: str | None = None,
) -> InAppNotification:
    row = InAppNotification(
        id=str(uuid.uuid4()),
        user_id=user_id,
        title=title,
        message=message,
        notification_type=notification_type,
        related_entity_id=related_entity_id,
        is_read=False,
        created_at=datetime.utcnow(),
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    logger.info("In-app notification created for user=%s type=%s", user_id, notification_type)
    return row
