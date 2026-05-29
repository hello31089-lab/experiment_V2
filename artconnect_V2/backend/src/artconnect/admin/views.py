import uuid
from datetime import datetime

from sqladmin import ModelView, action
from sqlmodel import Session
from starlette.requests import Request
from starlette.responses import RedirectResponse

from artconnect.db import engine
from artconnect.models import (
    AdminLog,
    City,
    Complaint,
    Event,
    Interest,
    MasterApplication,
    Notification,
    Swipe,
    User,
    UserEvent,
)


# ── Helper ────────────────────────────────────────────────────────────────────

def _write_admin_log(
    session: Session,
    request: Request,
    action_type: str,
    target_type: str,
    target_id: str,
) -> None:
    admin_id_str = request.session.get("admin_id", "")
    try:
        admin_id = uuid.UUID(admin_id_str)
    except ValueError:
        return  # fallback admin or malformed session — skip logging
    log = AdminLog(
        admin_id=admin_id,
        action_type=action_type,
        target_type=target_type,
        target_id=uuid.UUID(str(target_id)),
        created_at=datetime.utcnow(),
    )
    session.add(log)


def _notify_user(
    session: Session,
    user_id: uuid.UUID,
    notification_type: str,
    message: str,
    related_event_id: uuid.UUID | None = None,
) -> None:
    notif = Notification(
        user_id=user_id,
        type=notification_type,
        message=message,
        is_read=False,
        related_event_id=related_event_id,
        created_at=datetime.utcnow(),
    )
    session.add(notif)


def _redirect_list(request: Request, identity: str) -> RedirectResponse:
    return RedirectResponse(
        request.url_for("admin:list", identity=identity), status_code=303
    )


# ── A-1  Users ────────────────────────────────────────────────────────────────

class UserAdmin(ModelView, model=User):
    name = "Пользователь"
    name_plural = "Пользователи"
    icon = "fa-solid fa-users"

    column_list = [
        User.id, User.email, User.nickname, User.role,
        User.is_blocked, User.age, User.city_id, User.created_at,
    ]
    column_searchable_list = [User.email, User.nickname]
    column_sortable_list = [User.created_at, User.role, User.is_blocked]
    column_filters = [User.role, User.is_blocked, User.city_id]
    column_details_exclude_list = [User.password_hash]  # never show hash in UI

    can_create = False   # users register themselves
    can_delete = False   # use is_blocked instead
    can_edit = True      # allow changing role, is_blocked, etc.

    # A-5: Block user
    @action(
        name="block",
        label="Заблокировать",
        confirmation_message="Заблокировать выбранных пользователей?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def block_users(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                user = session.get(User, uuid.UUID(str(pk)))
                if user and not user.is_blocked:
                    user.is_blocked = True
                    session.add(user)
                    _write_admin_log(session, request, "BLOCK_USER", "USER", str(user.id))
            session.commit()
        return _redirect_list(request, self.identity)

    # A-5: Unblock user
    @action(
        name="unblock",
        label="Разблокировать",
        confirmation_message="Разблокировать выбранных пользователей?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def unblock_users(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                user = session.get(User, uuid.UUID(str(pk)))
                if user and user.is_blocked:
                    user.is_blocked = False
                    session.add(user)
                    _write_admin_log(session, request, "UNBLOCK_USER", "USER", str(user.id))
            session.commit()
        return _redirect_list(request, self.identity)


# ── A-2  Master applications ──────────────────────────────────────────────────

class MasterApplicationAdmin(ModelView, model=MasterApplication):
    name = "Заявка мастера"
    name_plural = "Заявки мастеров"
    icon = "fa-solid fa-file-pen"

    column_list = [
        MasterApplication.id,
        MasterApplication.user_id,
        MasterApplication.status,
        MasterApplication.portfolio_url,
        MasterApplication.created_at,
    ]
    column_details_list = [
        MasterApplication.id,
        MasterApplication.user_id,
        MasterApplication.description,
        MasterApplication.portfolio_url,
        MasterApplication.photos_urls,
        MasterApplication.status,
        MasterApplication.admin_comment,
        MasterApplication.created_at,
    ]
    column_sortable_list = [MasterApplication.created_at, MasterApplication.status]
    column_filters = [MasterApplication.status]

    can_create = False
    can_delete = False
    can_edit = True  # allow editing admin_comment and status directly

    # A-2: Approve application
    @action(
        name="approve",
        label="Одобрить",
        confirmation_message="Одобрить выбранные заявки и выдать статус Мастера?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def approve_applications(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                app = session.get(MasterApplication, int(pk))
                if app is None or app.status != "PENDING":
                    continue
                app.status = "APPROVED"
                session.add(app)

                user = session.get(User, app.user_id)
                if user:
                    user.role = "MASTER"
                    session.add(user)
                    _notify_user(
                        session,
                        user.id,
                        "MASTER_APPROVED",
                        "Ваша заявка на статус мастера одобрена. Теперь вы можете создавать мероприятия.",
                    )

                _write_admin_log(session, request, "APPROVE_APPLICATION", "APPLICATION", str(app.id))
            session.commit()
        return _redirect_list(request, self.identity)

    # A-2: Reject application
    @action(
        name="reject",
        label="Отклонить",
        confirmation_message="Отклонить выбранные заявки?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def reject_applications(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                app = session.get(MasterApplication, int(pk))
                if app is None or app.status != "PENDING":
                    continue
                app.status = "REJECTED"
                session.add(app)

                user = session.get(User, app.user_id)
                if user:
                    comment = app.admin_comment or "Заявка не соответствует требованиям."
                    _notify_user(
                        session,
                        user.id,
                        "MASTER_REJECTED",
                        f"Ваша заявка на статус мастера отклонена. Причина: {comment}",
                    )

                _write_admin_log(session, request, "REJECT_APPLICATION", "APPLICATION", str(app.id))
            session.commit()
        return _redirect_list(request, self.identity)


# ── A-3 / A-6  Events ─────────────────────────────────────────────────────────

class EventAdmin(ModelView, model=Event):
    name = "Мероприятие"
    name_plural = "Мероприятия"
    icon = "fa-solid fa-calendar-days"

    column_list = [
        Event.id, Event.title, Event.master_id, Event.category,
        Event.status, Event.event_date, Event.city_id, Event.is_free, Event.created_at,
    ]
    column_searchable_list = [Event.title]
    column_sortable_list = [Event.created_at, Event.event_date, Event.status]
    column_filters = [Event.status, Event.city_id, Event.category, Event.is_free, Event.is_pushkin_card]

    can_create = False
    can_delete = False
    can_edit = True  # allow editing rejection_reason, status

    # A-3: Publish event
    @action(
        name="publish",
        label="Опубликовать",
        confirmation_message="Опубликовать выбранные мероприятия?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def publish_events(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                event = session.get(Event, uuid.UUID(str(pk)))
                if event is None or event.status not in ("PENDING", "HIDDEN"):
                    continue
                event.status = "PUBLISHED"
                session.add(event)

                _notify_user(
                    session,
                    event.master_id,
                    "EVENT_APPROVED",
                    f"Ваше мероприятие «{event.title}» опубликовано.",
                    related_event_id=event.id,
                )
                _write_admin_log(session, request, "PUBLISH_EVENT", "EVENT", str(event.id))
            session.commit()
        return _redirect_list(request, self.identity)

    # A-3: Reject event
    @action(
        name="reject",
        label="Отклонить",
        confirmation_message="Отклонить выбранные мероприятия?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def reject_events(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                event = session.get(Event, uuid.UUID(str(pk)))
                if event is None or event.status != "PENDING":
                    continue
                event.status = "REJECTED"
                session.add(event)

                reason = event.rejection_reason or "Мероприятие не соответствует правилам сервиса."
                _notify_user(
                    session,
                    event.master_id,
                    "EVENT_REJECTED",
                    f"Ваше мероприятие «{event.title}» отклонено. Причина: {reason}",
                    related_event_id=event.id,
                )
                _write_admin_log(session, request, "REJECT_EVENT", "EVENT", str(event.id))
            session.commit()
        return _redirect_list(request, self.identity)

    # A-6: Hide published event
    @action(
        name="hide",
        label="Скрыть",
        confirmation_message="Скрыть выбранные мероприятия из публичного доступа?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def hide_events(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                event = session.get(Event, uuid.UUID(str(pk)))
                if event is None or event.status == "HIDDEN":
                    continue
                event.status = "HIDDEN"
                session.add(event)

                _notify_user(
                    session,
                    event.master_id,
                    "EVENT_CANCELED",
                    f"Ваше мероприятие «{event.title}» снято с публикации.",
                    related_event_id=event.id,
                )
                _write_admin_log(session, request, "HIDE_EVENT", "EVENT", str(event.id))
            session.commit()
        return _redirect_list(request, self.identity)


# ── A-4  Complaints ───────────────────────────────────────────────────────────

class ComplaintAdmin(ModelView, model=Complaint):
    name = "Жалоба"
    name_plural = "Жалобы"
    icon = "fa-solid fa-flag"

    column_list = [
        Complaint.id, Complaint.reporter_id, Complaint.target_type,
        Complaint.target_id, Complaint.reason, Complaint.status, Complaint.created_at,
    ]
    column_sortable_list = [Complaint.created_at, Complaint.status]
    column_filters = [Complaint.status, Complaint.target_type]

    can_create = False
    can_delete = False
    can_edit = True  # allow editing status and comment

    # A-4: Mark as reviewed
    @action(
        name="mark_reviewed",
        label="Принято в работу",
        confirmation_message="Отметить жалобы как принятые в работу?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def mark_reviewed(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                complaint = session.get(Complaint, int(pk))
                if complaint and complaint.status == "NEW":
                    complaint.status = "REVIEWED"
                    session.add(complaint)
                    _write_admin_log(
                        session, request, "REVIEW_COMPLAINT", "COMPLAINT", str(complaint.id)
                    )
            session.commit()
        return _redirect_list(request, self.identity)

    # A-4: Mark as resolved
    @action(
        name="mark_resolved",
        label="Решено",
        confirmation_message="Отметить жалобы как решённые?",
        add_in_detail=True,
        add_in_list=True,
    )
    async def mark_resolved(self, request: Request, pks: list) -> RedirectResponse:
        with Session(engine) as session:
            for pk in pks:
                complaint = session.get(Complaint, int(pk))
                if complaint and complaint.status != "RESOLVED":
                    complaint.status = "RESOLVED"
                    session.add(complaint)
                    _write_admin_log(
                        session, request, "RESOLVE_COMPLAINT", "COMPLAINT", str(complaint.id)
                    )
            session.commit()
        return _redirect_list(request, self.identity)


# ── A-8  Admin log (read-only) ────────────────────────────────────────────────

class AdminLogAdmin(ModelView, model=AdminLog):
    name = "Лог действий"
    name_plural = "Журнал администратора"
    icon = "fa-solid fa-list-check"

    column_list = [
        AdminLog.id, AdminLog.admin_id, AdminLog.action_type,
        AdminLog.target_type, AdminLog.target_id, AdminLog.created_at,
    ]
    column_sortable_list = [AdminLog.created_at]
    column_filters = [AdminLog.action_type, AdminLog.target_type]

    can_create = False
    can_edit = False
    can_delete = False


# ── Reference data (simple CRUD) ──────────────────────────────────────────────

class CityAdmin(ModelView, model=City):
    name = "Город"
    name_plural = "Города"
    icon = "fa-solid fa-city"
    column_list = [City.id, City.name]
    column_searchable_list = [City.name]


class InterestAdmin(ModelView, model=Interest):
    name = "Интерес"
    name_plural = "Интересы"
    icon = "fa-solid fa-palette"
    column_list = [Interest.id, Interest.name]
    column_searchable_list = [Interest.name]


# ── Supplementary read-only views ─────────────────────────────────────────────

class NotificationAdmin(ModelView, model=Notification):
    name = "Уведомление"
    name_plural = "Уведомления"
    icon = "fa-solid fa-bell"

    column_list = [
        Notification.id, Notification.user_id, Notification.type,
        Notification.is_read, Notification.created_at,
    ]
    column_sortable_list = [Notification.created_at]
    column_filters = [Notification.type, Notification.is_read]

    can_create = False
    can_edit = False
    can_delete = False


class SwipeAdmin(ModelView, model=Swipe):
    name = "Свайп"
    name_plural = "Свайпы"
    icon = "fa-solid fa-hand-pointer"

    column_list = [
        Swipe.id, Swipe.from_user_id, Swipe.to_user_id,
        Swipe.action, Swipe.is_mutual, Swipe.event_id, Swipe.created_at,
    ]
    column_filters = [Swipe.action, Swipe.is_mutual]
    column_sortable_list = [Swipe.created_at]

    can_create = False
    can_edit = False
    can_delete = False


class UserEventAdmin(ModelView, model=UserEvent):
    name = "Действие пользователя"
    name_plural = "Действия пользователей"
    icon = "fa-solid fa-ticket"

    column_list = [
        UserEvent.user_id, UserEvent.event_id,
        UserEvent.is_favorite, UserEvent.is_going,
        UserEvent.is_looking_company, UserEvent.has_ticket, UserEvent.updated_at,
    ]
    column_filters = [
        UserEvent.is_favorite, UserEvent.is_going,
        UserEvent.is_looking_company, UserEvent.has_ticket,
    ]

    can_create = False
    can_edit = False
    can_delete = False
