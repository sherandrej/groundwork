FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
# pip is only needed for the install; leaving it adds CVEs to the image.
RUN pip install --no-cache-dir -r requirements.txt && pip uninstall -y pip
COPY app.py .
USER 65534:65534
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz')"]
CMD ["python", "app.py"]
