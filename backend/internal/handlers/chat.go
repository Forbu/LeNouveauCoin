package handlers

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

// chatRequest is the body of POST /api/chat.
type chatRequest struct {
	Message string `json:"message" binding:"required,min=1,max=500"`
}

// chatSuggestion is an inline actionable card returned with the reply.
type chatSuggestion struct {
	Label string `json:"label"`
	Kind  string `json:"kind"` // "search" | "category" | "post"
	Value string `json:"value"`
}

// chatResponse is the JSON returned to the Flutter client.
// Shape is kept stable so the real LLM can be wired later without
// changing the frontend contract.
type chatResponse struct {
	Reply       string           `json:"reply"`
	Suggestions []chatSuggestion `json:"suggestions"`
}

// Chat is a mocked LLM endpoint.
//
// For the MVP we ignore the message and return a single canned
// response. The real LLM (Ollama / OpenAI / whatever) will be wired
// here later without changing the response shape.
func (s *Server) Chat(c *gin.Context) {
	var req chatRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "validation", "details": err.Error()})
		return
	}

	c.JSON(http.StatusOK, chatResponse{
		Reply: "🤖 Assistant en maintenance — la recherche intelligente arrive bientôt. En attendant, utilise la barre de recherche ci-dessus ou choisis une catégorie.",
		Suggestions: []chatSuggestion{
			{Label: "Voir toutes les catégories", Kind: "category", Value: "all"},
			{Label: "Déposer une annonce", Kind: "post", Value: "/post"},
		},
	})
}
