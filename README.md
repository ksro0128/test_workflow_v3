# test_workflow_v3

Django REST API project with AWS deployment

## Project Information

- **Python**: 3.12
- **Django**: 5.2.7
- **Database**: postgresql

## Tech Stack

- **Backend**: Django REST Framework
- **Authentication**: JWT
- **Cache**: Redis
- **Task Queue**: Celery
- **Deployment**: AWS ecs-fargate
- **Infrastructure**: Terraform
## Quick Start

### Prerequisites

- Docker & Docker Compose
- Terraform >= 1.0
- AWS Account with S3 access (required for file storage)

### Local Development

1. Clone the repository:
```bash
git clone <repository-url>
cd test_workflow_v3
```

2. Copy and configure environment variables:
```bash
cp .env.example .env
```

**Important**: Edit `.env` and add your AWS credentials:
```bash
AWS_ACCESS_KEY_ID=your-access-key-id
AWS_SECRET_ACCESS_KEY=your-secret-access-key
AWS_STORAGE_BUCKET_NAME=test_workflow_v3-media-prod
```

3. Start all services:
```bash
docker compose up -d
```

This will start:
- PostgreSQL database (port 5432)
- Redis (port 6379)
- Django backend (port 8000)
- WebSocket server (port 8001)
- Celery worker
- Celery beat scheduler
4. Run database migrations:
```bash
docker compose exec backend uv run python manage.py migrate
```

5. Create a superuser:
```bash
docker compose exec backend uv run python manage.py createsuperuser
```

6. Access the application:
- Admin: http://localhost:8000/admin/
- API Docs: http://localhost:8000/api/docs/ (when configured)
- WebSocket: ws://localhost:8001/
## Project Structure

```
test_workflow_v3/
├── backend/              # Django application
│   ├── apps/            # Django apps
│   ├── config/          # Django settings
│   └── requirements/    # Python dependencies
├── docker/              # Dockerfiles
├── terraform/           # Infrastructure as Code
├── .github/workflows/   # CI/CD pipelines
└── docs/               # Documentation
```

## Development

### Running Tests

```bash
docker compose exec backend uv run pytest
```

### Code Quality

```bash
# Format code
docker compose exec backend uv run black .

# Lint
docker compose exec backend uv run ruff check .

# Type check
docker compose exec backend uv run mypy .
```

## Deployment

### Infrastructure Setup

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### Application Deployment

Deployment is automated via github-actions on push to main branch.
## Environment Variables

See `.env.example` for required environment variables.

## S3 File Storage

This project uses AWS S3 with presigned URLs for all file operations (both static and media files).

### Architecture

- **No automatic file storage**: Files are NOT stored in Django's file system
- **Client-side uploads**: Frontend uploads files directly to S3 using presigned URLs
- **Presigned URLs**: Backend generates temporary signed URLs for secure uploads/downloads

### Implementing Presigned URL Endpoints

Create API endpoints in your Django apps to generate presigned URLs:

```python
import boto3
from django.conf import settings
from rest_framework.decorators import api_view
from rest_framework.response import Response

@api_view(['POST'])
def get_upload_url(request):
    """Generate presigned URL for uploading to S3"""
    s3_client = boto3.client(
        's3',
        aws_access_key_id=settings.AWS_ACCESS_KEY_ID,
        aws_secret_access_key=settings.AWS_SECRET_ACCESS_KEY,
        region_name=settings.AWS_S3_REGION_NAME,
    )

    filename = request.data.get('filename')
    file_key = f'uploads/{filename}'

    presigned_url = s3_client.generate_presigned_url(
        'put_object',
        Params={
            'Bucket': settings.AWS_STORAGE_BUCKET_NAME,
            'Key': file_key,
        },
        ExpiresIn=settings.AWS_PRESIGNED_URL_EXPIRY
    )

    return Response({
        'upload_url': presigned_url,
        'file_key': file_key
    })
```

For more details, see [AWS boto3 presigned URL documentation](https://boto3.amazonaws.com/v1/documentation/api/latest/guide/s3-presigned-urls.html).

## License

MIT
