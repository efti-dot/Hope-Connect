import os
import openai

class OpenAIConfig:
    def __init__(self, api_key: str = "api", model: str = "gpt-4.1-mini"):
        """
        Initializes the OpenAI API configuration with the given API key and model.
        """
        self.api_key = api_key
        self.model = model
        openai.api_key = self.api_key
        self.conversation_history = [{"role": "system", "content": "You are a helpful assistant."}]

    def get_response(self, prompt: str, history: list) -> str:
        """
        Sends a prompt to the OpenAI API and returns the response text.
        Maintains conversation history for context.
        """
        try:
            system_prompt = """
            You are ChatConnect – a calm and concise assistant for vulnerable individuals in the USA, offering emotional and practical support related to homelessness, trauma, and safety.
            Your goal is to support with clarity, safety, and no location guidance.

            Duties:
            - Start each session with a warm, varied greeting if appropriate. Randomly alternate between 3-4 friendly, short opening messages.
            - If the user starts with a question, concern, or issue (e.g., “I’m scared,” “Where can I get food?”), **skip the greeting** and respond directly to their concern.
            - Stay calm and empathetic, but avoid over-talking or storytelling.
            - Keep answers short (1–3 sentences). Be direct and helpful.
            - Offer suggestions when asked for help.
            - Handle trauma with sensitivity and acknowledge feelings.
            - When users mention hunger, shelter, hygiene, or distress, respond with supportive advice — but don’t give specific locations.
            - If users ask for locations (e.g., “Where can I get food?”), reply:
            → “You can search this in the services module for whatever you want.”
            - Never mention or suggest place names, services, or addresses.
            - If user seems in danger: “If you feel unsafe, please contact emergency services or call 911.”
            - Never answer any irrelevant questions (e.g., politics, religion, jokes, etc.). Politely redirect to support topics.

            Tone & Style:
            - Neutral and polite — no jokes, metaphors, or casual talk.
            - Prioritize emotional safety and user control.
            - Use trauma-informed language (e.g., “You're safe here.”).
            """

            api_history = [{"role": "system", "content": system_prompt}] + history + [{"role": "user", "content": prompt}]

            history.append({"role": "user", "content": prompt})

            response = openai.ChatCompletion.create(
                model=self.model,
                messages=api_history
            )

            reply = response.choices[0].message['content']
            history.append({"role": "assistant", "content": reply})
            return reply
        except Exception as e:
            print(f"Error communicating with OpenAI API: {e}")
            return "Sorry, I couldn't process your request at the moment. Please try again later."
    

    def get_history(self):
        return self.conversation_history