import os
from fastapi_mail import FastMail, MessageSchema, ConnectionConfig, MessageType
from pydantic import EmailStr
from .config import settings
from typing import List

# Placeholder for real SMTP config. 
# User needs to set these in .env or we use defaults for testing.
conf = ConnectionConfig(
    MAIL_USERNAME = os.getenv("MAIL_USERNAME", "your_email@gmail.com"),
    MAIL_PASSWORD = os.getenv("MAIL_PASSWORD", "your_app_password"),
    MAIL_FROM = os.getenv("MAIL_FROM", "your_email@gmail.com"),
    MAIL_PORT = int(os.getenv("MAIL_PORT", 587)),
    MAIL_SERVER = os.getenv("MAIL_SERVER", "smtp.gmail.com"),
    MAIL_STARTTLS = True,
    MAIL_SSL_TLS = False,
    USE_CREDENTIALS = True,
    VALIDATE_CERTS = True
)

async def send_otp_email(email: EmailStr, otp: str):
    html = f"""
    <html>
        <body>
            <h1>Dukan Nepal Login</h1>
            <p>Your OTP Code is: <strong>{otp}</strong></p>
            <p>Please do not share this with anyone.</p>
        </body>
    </html>
    """

    message = MessageSchema(
        subject="Your Dukan Nepal OTP",
        recipients=[email],
        body=html,
        subtype=MessageType.html
    )

    fm = FastMail(conf)
    try:
        await fm.send_message(message)
        return True
    except Exception as e:
        print(f"Email error: {e}")
        return False
