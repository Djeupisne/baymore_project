FROM ghcr.io/cirruslabs/flutter:stable

WORKDIR /app
COPY . .

RUN cd baymore_app && flutter pub get && flutter build web --release

RUN npm install -g serve
EXPOSE 8080
CMD ["serve", "-s", "baymore_app/build/web", "-l", "8080"]