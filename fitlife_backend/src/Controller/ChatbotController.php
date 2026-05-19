<?php

namespace App\Controller;

use App\Entity\NutritionLog;
use App\Repository\UserRepository;
use App\Service\OllamaService;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/chatbot')]
class ChatbotController extends AbstractController
{
    #[Route('/message', name: 'api_chatbot_message', methods: ['POST'])]
    public function message(
        Request $request,
        UserRepository $userRepository,
        EntityManagerInterface $em,
        OllamaService $ollamaService
    ): JsonResponse {
        $data = json_decode($request->getContent(), true);

        $message = trim($data['message'] ?? '');
        $userId = $data['userId'] ?? null;

        if ($message === '') {
            return $this->json([
                'reply' => 'Ask me something about nutrition, workouts, or your progress.'
            ]);
        }

        $user = $userRepository->find($userId);

        if (!$user) {
            return $this->json([
                'reply' => 'I could not find your profile. Please login again.'
            ], 404);
        }

        $startDate = (new \DateTimeImmutable())->setTime(0, 0, 0);

        $logs = $em->getRepository(NutritionLog::class)
            ->createQueryBuilder('n')
            ->where('n.user = :user')
            ->andWhere('n.logDate >= :startDate')
            ->setParameter('user', $user)
            ->setParameter('startDate', $startDate)
            ->getQuery()
            ->getResult();

        $caloriesToday = 0;
        $proteinToday = 0;
        $carbsToday = 0;
        $fatToday = 0;

        foreach ($logs as $log) {
            $caloriesToday += $log->getCalories() ?? 0;
            $proteinToday += $log->getProtein() ?? 0;
            $carbsToday += $log->getCarbs() ?? 0;
            $fatToday += $log->getFat() ?? 0;
        }

        $dailyCalories = $user->getDailyCalories() ?? 0;
        $dailyProtein = $user->getDailyProtein() ?? 0;

        $caloriesLeft = max(0, $dailyCalories - $caloriesToday);
        $proteinLeft = max(0, $dailyProtein - $proteinToday);

        $prompt = "
You are FitLife AI Coach, a practical fitness and nutrition assistant inside a mobile app.

Rules:
- Answer in a helpful, direct, motivating tone.
- Keep answers short unless the user asks for detail.
- Do not invent app features.
- Do not give medical diagnosis.
- Use the user's real profile and today's nutrition data.
- If the user asks about dangerous diets, steroids, eating disorders, or medical issues, advise consulting a professional.
- Max 6 sentences.

User profile:
Name: {$user->getName()}
Age: {$user->getAge()}
Sex: {$user->getSex()}
Height: {$user->getHeight()} cm
Weight: {$user->getWeight()} kg
Goal: {$user->getGoal()}
Daily calories target: {$dailyCalories} kcal
Daily protein target: {$dailyProtein} g

Today's nutrition:
Calories eaten: {$caloriesToday} kcal
Protein eaten: {$proteinToday} g
Carbs eaten: {$carbsToday} g
Fat eaten: {$fatToday} g
Calories left: {$caloriesLeft} kcal
Protein left: {$proteinLeft} g

User message:
{$message}
";

        $reply = $ollamaService->ask($prompt);

        return $this->json([
            'reply' => $reply,
        ]);
    }
    #[Route('/warmup', name: 'api_chatbot_warmup', methods: ['GET'])]
    public function warmup(OllamaService $ollamaService): JsonResponse
    {
        $reply = $ollamaService->ask(
            'Reply only with: FitLife AI ready.'
        );

        return $this->json([
            'message' => $reply,
        ]);
    }
}
