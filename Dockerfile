FROM ghcr.io/cirruslabs/flutter:stable

WORKDIR /app
COPY . .

RUN cd baymore_app && flutter pub get && flutter build web --release

EXPOSE 8080
CMD ["python3", "-m", "http.server", "8080", "--directory", "baymore_app/build/web", "--bind", "0.0.0.0"]