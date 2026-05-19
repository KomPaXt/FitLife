<?php

namespace App\Service;

class OllamaService
{
    private string $ollamaUrl = 'http://192.168.11.200:11434/api/generate';
    private string $model = 'llama3.1:8b';

    public function ask(string $prompt): string
    {
        $payload = [
            'model' => $this->model,
            'prompt' => $prompt,
            'stream' => false,
            'keep_alive' => '30m',
        ];

        $ch = curl_init($this->ollamaUrl);

        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_HTTPHEADER => [
                'Content-Type: application/json',
            ],
            CURLOPT_POSTFIELDS => json_encode($payload),
            CURLOPT_TIMEOUT => 90,
            CURLOPT_CONNECTTIMEOUT => 5,
        ]);

        $response = curl_exec($ch);

        if ($response === false) {
            curl_close($ch);
            return 'FitLife AI is not available right now.';
        }

        $statusCode = curl_getinfo($ch, CURLINFO_RESPONSE_CODE);

        curl_close($ch);

        if ($statusCode < 200 || $statusCode >= 300) {
            return 'FitLife AI is not available right now.';
        }

        $data = json_decode($response, true);

        return $data['response'] ?? 'I could not generate a response.';
    }
}
