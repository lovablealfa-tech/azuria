
import React, { useState, useRef, useEffect } from "react";
import { Card, CardContent } from "@/components/ui/card";
import { useAIChatbot } from "@/hooks/useAIChatbot";
import ChatHeader from "./chat/ChatHeader";
import ChatMessage from "./chat/ChatMessage";
import ChatInput from "./chat/ChatInput";
import TypingIndicator from "./chat/TypingIndicator";
import ChatFloatingButton from "./chat/ChatFloatingButton";

interface AIChatbotProps {
  userId?: string;
  className?: string;
}

export default function AIChatbot({ userId, className = "" }: AIChatbotProps) {
  // Add error boundary for the entire component
  const [hasError, setHasError] = useState(false);
  const [chatbotData, setChatbotData] = useState<any>(null);

  // Safe hook initialization
  useEffect(() => {
    try {
      // This will be set after the component mounts and React is ready
      const data = {
        session: null,
        isTyping: false,
        isOpen: false,
        startSession: () => {},
        sendMessage: () => {},
        closeSession: () => {},
        toggleChat: () => {}
      };
      setChatbotData(data);
    } catch (error) {
      console.error('Error initializing AIChatbot:', error);
      setHasError(true);
    }
  }, []);

  // Try to use the hook only after initial render
  let hookData;
  try {
    if (!hasError && chatbotData !== null) {
      hookData = useAIChatbot(userId);
    }
  } catch (error) {
    console.error('Error using AIChatbot hook:', error);
    setHasError(true);
  }

  // Use hook data or fallback
  const { session, isTyping, isOpen, startSession, sendMessage, closeSession, toggleChat } = hookData || {
    session: null,
    isTyping: false,
    isOpen: false,
    startSession: () => {},
    sendMessage: () => {},
    closeSession: () => {},
    toggleChat: () => {}
  };

  const [inputMessage, setInputMessage] = useState("");
  const [isMinimized, setIsMinimized] = useState(false);
  const messagesEndRef = useRef<HTMLDivElement>(null);

  const scrollToBottom = () => {
    try {
      messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
    } catch (error) {
      console.error('Error scrolling to bottom:', error);
    }
  };

  useEffect(() => {
    if (!hasError) {
      scrollToBottom();
    }
  }, [session?.messages, isTyping, hasError]);

  const handleSendMessage = () => {
    try {
      if (inputMessage.trim() && session) {
        sendMessage(inputMessage);
        setInputMessage("");
      }
    } catch (error) {
      console.error('Error sending message:', error);
    }
  };

  const handleSuggestedAction = (action: string) => {
    try {
      if (session) {
        sendMessage(action);
      }
    } catch (error) {
      console.error('Error handling suggested action:', error);
    }
  };

  // Show error state
  if (hasError) {
    return null; // Silently fail for now
  }

  // Show loading state while initializing
  if (chatbotData === null) {
    return null; // Don't render until ready
  }

  if (!isOpen) {
    return (
      <ChatFloatingButton 
        onClick={toggleChat}
        className={className}
      />
    );
  }

  return (
    <div className={`fixed bottom-6 right-6 z-50 ${className}`}>
      <Card className={`w-96 shadow-xl border-2 border-blue-200 ${isMinimized ? 'h-16' : 'h-[600px]'} transition-all duration-300`}>
        <ChatHeader
          isMinimized={isMinimized}
          onToggleMinimize={() => setIsMinimized(!isMinimized)}
          onClose={closeSession}
        />

        {!isMinimized && (
          <CardContent className="flex flex-col h-[calc(600px-80px)] p-0">
            {/* Messages Area */}
            <div className="flex-1 overflow-y-auto p-4 space-y-4">
              {session?.messages.map((message) => (
                <ChatMessage
                  key={message.id}
                  message={message}
                  onSuggestedAction={handleSuggestedAction}
                />
              ))}

              {/* Typing Indicator */}
              {isTyping && <TypingIndicator />}
              
              <div ref={messagesEndRef} />
            </div>

            {/* Input Area */}
            <ChatInput
              value={inputMessage}
              onChange={setInputMessage}
              onSend={handleSendMessage}
              disabled={isTyping}
            />
          </CardContent>
        )}
      </Card>
    </div>
  );
}
