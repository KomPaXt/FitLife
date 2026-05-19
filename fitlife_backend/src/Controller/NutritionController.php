<?php

namespace App\Controller;

use App\Entity\NutritionLog;
use App\Repository\UserRepository;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/nutrition')]
class NutritionController extends AbstractController
{
    #[Route('/add', name: 'api_nutrition_add', methods: ['POST'])]
    public function addNutrition(
        Request $request,
        UserRepository $userRepository,
        EntityManagerInterface $em
    ): JsonResponse {
        $data = json_decode($request->getContent(), true);

        if (!$data) {
            return $this->json(['message' => 'Invalid JSON'], 400);
        }

        $user = $userRepository->find($data['userId'] ?? null);

        if (!$user) {
            return $this->json(['message' => 'User not found'], 404);
        }

        $log = new NutritionLog();
        $log->setUser($user);
        $log->setFoodName($data['foodName'] ?? 'Unknown food');
        $log->setCalories((int) ($data['calories'] ?? 0));
        $log->setProtein((int) ($data['protein'] ?? 0));
        $log->setCarbs((int) ($data['carbs'] ?? 0));
        $log->setFat((int) ($data['fat'] ?? 0));
        $log->setQuantity((int) ($data['quantity'] ?? 0));
        $log->setLogDate(new \DateTimeImmutable());

        $em->persist($log);
        $em->flush();

        return $this->json([
            'message' => 'Nutrition log added successfully',
            'nutritionLog' => [
                'id' => $log->getId(),
                'foodName' => $log->getFoodName(),
                'calories' => $log->getCalories(),
                'protein' => $log->getProtein(),
                'carbs' => $log->getCarbs(),
                'fat' => $log->getFat(),
                'quantity' => $log->getQuantity(),
                'logDate' => $log->getLogDate()?->format('Y-m-d H:i:s'),
            ],
        ], 201);
    }

    #[Route('/user/{id}', name: 'api_nutrition_user_logs', methods: ['GET'])]
    public function getUserNutritionLogs(
        int $id,
        UserRepository $userRepository,
        EntityManagerInterface $em
    ): JsonResponse {
        $user = $userRepository->find($id);

        if (!$user) {
            return $this->json(['message' => 'User not found'], 404);
        }

        $logs = $em->getRepository(NutritionLog::class)->findBy(
            ['user' => $user],
            ['logDate' => 'DESC']
        );

        $result = [];

        foreach ($logs as $log) {
            $result[] = [
                'id' => $log->getId(),
                'foodName' => $log->getFoodName(),
                'calories' => $log->getCalories(),
                'protein' => $log->getProtein(),
                'carbs' => $log->getCarbs(),
                'fat' => $log->getFat(),
                'quantity' => $log->getQuantity(),
                'logDate' => $log->getLogDate()?->format('Y-m-d H:i:s'),
            ];
        }

        return $this->json($result);
    }
    #[Route('/user/{id}/filter/{filter}', name: 'api_nutrition_user_logs_filter', methods: ['GET'])]
    public function getFilteredNutritionLogs(
        int $id,
        string $filter,
        UserRepository $userRepository,
        EntityManagerInterface $em
    ): JsonResponse {
        $user = $userRepository->find($id);

        if (!$user) {
            return $this->json(['message' => 'User not found'], 404);
        }

        $now = new \DateTimeImmutable();

        if ($filter === 'today') {
            $startDate = $now->setTime(0, 0, 0);
        } elseif ($filter === 'week') {
            $startDate = $now->modify('monday this week')->setTime(0, 0, 0);
        } elseif ($filter === 'month') {
            $startDate = $now->modify('first day of this month')->setTime(0, 0, 0);
        } else {
            $startDate = null;
        }

        $qb = $em->getRepository(NutritionLog::class)
            ->createQueryBuilder('n')
            ->where('n.user = :user')
            ->setParameter('user', $user)
            ->orderBy('n.logDate', 'DESC');

        if ($startDate !== null) {
            $qb->andWhere('n.logDate >= :startDate')
                ->setParameter('startDate', $startDate);
        }

        $logs = $qb->getQuery()->getResult();

        $result = [];

        foreach ($logs as $log) {
            $result[] = [
                'id' => $log->getId(),
                'foodName' => $log->getFoodName(),
                'calories' => $log->getCalories(),
                'protein' => $log->getProtein(),
                'carbs' => $log->getCarbs(),
                'fat' => $log->getFat(),
                'quantity' => $log->getQuantity(),
                'logDate' => $log->getLogDate()?->format('Y-m-d H:i:s'),
            ];
        }

        return $this->json($result);
    }
    #[Route('/summary/{id}', name: 'api_nutrition_summary', methods: ['GET'])]
    public function getNutritionSummary(
        int $id,
        UserRepository $userRepository,
        EntityManagerInterface $em
    ): JsonResponse {
        $user = $userRepository->find($id);

        if (!$user) {
            return $this->json(['message' => 'User not found'], 404);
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

        foreach ($logs as $log) {
            $caloriesToday += $log->getCalories() ?? 0;
            $proteinToday += $log->getProtein() ?? 0;
        }

        return $this->json([
            'caloriesToday' => $caloriesToday,
            'proteinToday' => $proteinToday,
            'dailyCalories' => $user->getDailyCalories(),
            'dailyProtein' => $user->getDailyProtein(),
            'caloriesLeft' => max(0, ($user->getDailyCalories() ?? 0) - $caloriesToday),
            'proteinLeft' => max(0, ($user->getDailyProtein() ?? 0) - $proteinToday),
        ]);
    }
}
