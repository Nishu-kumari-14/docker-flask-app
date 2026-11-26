FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Create a non-root user
RUN useradd --create-home appuser

COPY app.py .

# Run application as non-root user
USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
