package main

import (
	"log"
	"net/http"

	"backend/db"
	"backend/handlers"
)

func cors(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "http://localhost:3000")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func main() {
	database := db.Connect()
	if sqlDB, err := database.DB(); err == nil {
		defer sqlDB.Close()
	}

	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/shops", handlers.GetShops(database))
	mux.HandleFunc("POST /api/auth/register", handlers.Register(database))
	mux.HandleFunc("POST /api/auth/login", handlers.Login(database))

	log.Println("Server jalan di :8080")
	log.Fatal(http.ListenAndServe(":8080", cors(mux)))
}
