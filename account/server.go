package account

import (
	"context"
	"fmt"
	"net"

	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection"
)

type grpcServer struct {
	service Service
}

func ListenGRPC(s Service, port int) error {
	lis, err := net.Listen("tcp", fmt.Sprintf(":%d", port))
	if err != nil {
		return err
	}

	serv := grpc.NewServer()
	// pb.(Serv,)
	reflection.Register(serv)
	return serv.Serve(lis)

}
func (s *grpcServer) PostAccount(ctx context.Context, req *pb.) (*pb., error) {

	account, err := s.service.PostAccount(ctx, req.Name)
	if err != nil {
		return nil, err
	}

	return &pb.{}
}

func (s *grpcServer) GetAccount(ctx context.Context, req *pb.) (*pb., error) {
	account, err := s.service.GetAccountByID(ctx, req.ID)
	if err != nil {
		return nil, err
	}

	return &pb.{}
}

func (s *grpcServer) GetAccounts(ctx context.Context, req *pb.) (*pb., error) {
	account, err := s.service.GetAccounts(ctx, req.)
	if err != nil {
		return nil, err
	}

	return &pb.{}
}
