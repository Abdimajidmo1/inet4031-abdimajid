FROM python:3.13-slim

WORKDIR /app

COPY --chmod=644 requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY --chmod=644 app.py model.joblib ./

USER 10001

EXPOSE 5001

CMD ["python", "app.py"]
