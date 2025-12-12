# Dukan Nepal

**नेपालको डिजिटल बजार**  
A **secure, compliant, scalable** delivery platform for Nepal.

## Compliance
- Nepal IT Act 2063
- Encrypted PII
- OTP on delivery
- Merchant PAN/VAT verification

## Tech Stack
- **Backend**: FastAPI + SQLModel + PostgreSQL
- **Frontend**: Flutter (Web + Mobile)
- **Maps**: OpenStreetMap
- **Payments**: Khalti (Sandbox → Live)
- **Hosting**: Railway.app (Free) → AWS (Later)
- **CI/CD**: GitHub Actions

## Local Setup
```bash
docker-compose up --build
cd frontend && flutter run

