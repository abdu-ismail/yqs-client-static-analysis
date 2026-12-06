if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[writelszd]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[writelszd]
GO

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[writezdmx]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[writezdmx]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS OFF 
GO








CREATE PROCEDURE writelszd 
	(
	@yhbh int,
	@djdm varchar(20),
	@zh varchar(18),
	@xm varchar(50),
	@dlsj datetime,
	@jssj datetime,
	@js int,
	@zjm varchar(18),
	@zjip varchar(16),
	@dlip varchar(20),
	@dj  money,
	@dw money,
	@czydh varchar(16),
	@lxyh int,
	@tcfs int,
	@yhkssj varchar(10),
	@yhjssj  varchar(10),
	@yhfy money,
	@yh int,
	@ptfy money,
	@bsfy money,
	@yhksjfsj datetime,
	@kssj datetime,
	@yhksqfy money,
	@qssj varchar(10),
	@jzsj varchar(10),
	@ysfl money
	)	
AS
	if exists(select zh from lszd where zh=@zh)
		begin
			update lszd set yhbh=@yhbh,djdm=@djdm,xm=@xm,dlsj=@dlsj,jssj=@jssj,js=@js,zjm=@zjm,zjip=@zjip,dlip=@dlip,dj=@dj,dw=@dw,lxyh=@lxyh,czydh=@czydh,zctc=@tcfs,yhkssj=@yhkssj,yhjssj=@yhjssj,yhfy=@yhfy,yh=@yh,ptfy=@ptfy,bsfy=@bsfy,yhksjfsj=@yhksjfsj,kssj=@kssj,yhksqfy=@yhksqfy,qssj=@qssj,jzsj=@jzsj,ysfl=@ysfl where zh=@zh
		end
	else
		begin
			insert lszd(yhbh,djdm,zh,xm,dlsj,jssj,js,zjm,zjip,dlip,dj,dw,lxyh,czydh,zctc,yhkssj,yhjssj,yhfy,yh,ptfy,bsfy,yhksjfsj,kssj,yhksqfy,qssj,jzsj,ysfl)
			values(@yhbh,@djdm,@zh,@xm,@dlsj,@jssj,@js,@zjm,@zjip,@dlip,@dj,@dw,@lxyh,@czydh,@tcfs,@yhkssj,@yhjssj,@yhfy,@yh,@ptfy,@bsfy,@yhksjfsj,@kssj,@yhksqfy,@qssj,@jzsj,@ysfl)
		end
	return 0
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS OFF 
GO



CREATE PROCEDURE writezdmx
	(
	@yhbh int,
	@djdm varchar(20),
	@zh varchar(18),
	@xm varchar(50),
	@dlsj datetime,
	@jssj datetime,
	@js int,
	@zjm varchar(18),
	@zjip varchar(16),
	@dlip varchar(20),
	@dj  money,
	@dw money,
	@fy money,
	@czydh varchar(16),
	@fenlei varchar(12),
	@paymode smallint,
	@baoyue smallint,
	@byend smallint,---包月结束
	@userleft money,
	@czjf int,
	@tcfs int,
	@bsjssj datetime,
	@bsend smallint,  ---包时结束
	@rectime datetime,
	@tmpsurplus money output,
	@tmpsysjje money output,
	@zjh varchar(20),
	@offopen int output,
	@hjjl varchar(250),
	@dqye money,
	@hyzdjz int,
	@dlfs smallint,
	@jzfs smallint  ---结帐下机方式
	)
 AS
	declare @mytran int,
		@tmpye money,
		@tmpsjje money,
		@tmpyxx smallint,
		@tmplxyh smallint,
		@tmpljyfe money,
		@khsj datetime,
		@tmpmfjssj datetime,
		@tmpjs money,
		@tmplimit money,
		@tmpbs int
        select @offopen=0 
	if @fenlei='Super admin'
		begin
			select @mytran=@@trancount
				if @mytran=0
				   begin tran updatewrite
                       			else
				   save tran updatewrite
				select @tmpsurplus=0
				select @tmpsysjje=0
				insert zdmx(yhbh,djdm,zh,xm,dlsj,jssj,js,zjm,zjip,dlip,dj,dw,fy,scye,lxyh,czydh,zjh,zs)
				values(@yhbh,@djdm,@zh,@xm,@dlsj,@jssj,@js,@zjm,@zjip,@dlip,@dj,@dw,@fy,0,@jzfs,@czydh,@zjh,0)
				if @@error<>0
			                   begin
			        	              rollback tran updatewrite
					return -103
				   end
			           commit tran updatewrite
		end
	if @fenlei='LOGIN' or @fenlei='BAOSHI'
		begin     --login baoshi
			if exists(select zh from zhxx where zh=@zh)   ---帐号存在
			   begin
				select @mytran=@@trancount
				if @mytran=0
				   begin tran updatewrite
                       			else
				   save tran updatewrite

				if @djdm='Temporary user' and @paymode=1 ---先上机后付费
					begin
						select @tmpye=0
						select @tmpsurplus=0
						select @tmpsysjje=0
						select @tmpye=ye,@tmpsjje=sjje,@tmpljyfe=ljyfe,@tmpyxx=yxx,@khsj=khsj,@tmpjs=js,@tmplimit=xssc  from zhxx where zh=@zh
						if @fenlei='LOGIN' 
				        	begin  --login
							if @baoyue=4 
							   begin
								if @bsend=1
									begin
										select @offopen=0
										update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
										if @@error<>0
			                   						begin
			        	             					 	rollback tran updatewrite
												return -104
				   							end
									end
								else
									begin
										if @tcfs=1
												begin
									       				 update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
												end
												else
												begin
									       				 update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
												end
												if @@error<>0
			                   								begin
			        	             									 rollback tran updatewrite
													return -108
				   								end	
									end
							   end		
							else
							  begin      	
						         	
								if @tcfs=1
									begin
									        update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
										if @@error<>0
			                   					begin
			        	             						 rollback tran updatewrite
												return -105
				   						end
									end
								else
									begin
									        update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
									end
									if @@error<>0
			                   					begin
			        	             						 rollback tran updatewrite
												return -105
				   						end
							  end
						end---login11
					        if @fenlei='BAOSHI'
							begin
								if @bsend=1   --包时结束
									begin
										
											
												if @tcfs=1
												begin
									       				 update zhxx set zhdlsj=@bsjssj,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
												end												else
												begin
									       				 update zhxx set zhdlsj=@bsjssj,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
												end
												if @@error<>0
			                   								begin
			        	             									 rollback tran updatewrite
															return -108
				   									end	
											
									end
								else   --包时未结束
									begin
										if @tcfs=1
											begin
									       			update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
											end
										else
											begin
									       			update zhxx set zhdlsj=@rectime,js=js+@js,jysj=@rectime,qydm=@dlip where zh=@zh
											end
											if @@error<>0
			                   							begin
			        	             							 rollback tran updatewrite
													return -109
				   								end	
									end
							end---baoshi11 
					end
				else  ---先付费后上机
				begin
				select @tmpye=ye,@tmpsjje=sjje,@tmpljyfe=ljyfe,@tmpyxx=yxx,@khsj=khsj,@tmpjs=js,@tmplimit=xssc  from zhxx where zh=@zh
				if @dqye<=@userleft 
					begin
						select @tmpsurplus=0
						select @tmpsysjje=0
					end
				if @dqye>@userleft
					begin
						select @tmpsurplus=@tmpye-@fy
						if @tmpsurplus<0 
				   			begin
								select @fy=@fy+@tmpsurplus
								select @tmpsurplus=0	
				   			end
					
						select @tmpsysjje=@tmpsjje-@fy
						if @tmpsysjje<0 
				 			begin
					        		select @tmpsysjje=0
							end
					end
				
				
				
				
				if @fenlei='LOGIN' 
				        begin  --login
					if @djdm='Temporary user'
						begin
							if @baoyue=4 
							   begin
								if @bsend=1
									begin
										select @offopen=1
										update zhxx set yxx=0,ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
										if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
										begin
											insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
											values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@zjm)
										end
										if @@error<>0
			                   						begin
			        	             					 	rollback tran updatewrite
												return -104
				   							end
									end
								else
									begin
										if @tcfs=1
												begin
									       				 update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
												end
												else
												begin
									       				 update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
												end
												if @@error<>0
			                   								begin
			        	             									 rollback tran updatewrite
													return -108
				   								end	
									end
							   end		
							else
							  begin      	
						         	if @tmpsurplus<=@userleft and @tmpyxx=1
									begin
								select @offopen=1
								update zhxx set yxx=0,ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
								if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
									begin
										insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
										values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@zjm)
									end
								if @@error<>0
			                   				begin
			        	             					 rollback tran updatewrite
									return -104
				   				end
							end
							else
								begin
									if @tcfs=1
									begin
									        update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
									end
									else
									begin
									        update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
									end
									if @@error<>0
			                   					begin
			        	             						 rollback tran updatewrite
										return -105
				   					end
								end
							end
						end
						if @djdm<>'Temporary user' 
							begin
								if @baoyue=0 or @baoyue=4  ---不是包月帐号
									begin
									        if @djdm<>'Temporary user'  and @djdm<>'Free user'
											begin
												if @hyzdjz=1
													begin
														update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,czjf=czjf+@czjf,zxzt=0,qydm=@dlip,zhdlsj=@rectime,jysj=@rectime,js=js+@js where zh=@zh
													end
												else
													begin
														update zhxx set czjf=czjf+@czjf,zxzt=0,qydm=@dlip,zhdlsj=@rectime,jysj=@rectime,js=js+@js where zh=@zh
													end
											end
										else
											begin
												update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,czjf=czjf+@czjf,js=js+@js,zxzt=0,qydm=@dlip,zhdlsj=@rectime,jysj=@rectime where zh=@zh
											end
									end
								if @baoyue=1 or @baoyue=2 or @baoyue=3     ---包月帐号
									begin
										select @tmpye=@tmplimit-@tmpjs
										if @byend=1    ---包月结束
										 	begin
												update zhxx set yxx=0,ye=0,sjje=0,zxzt=0,qydm=@dlip,zhdlsj=@rectime,jysj=@rectime,js=js+@js where zh=@zh
											end										
										else   ---包月未结束
											begin
												update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zxzt=0,qydm=@dlip,zhdlsj=@rectime,jysj=@rectime,js=js+@js where zh=@zh
											end
									end
									if @@error<>0
			                   					begin
			        	             						 rollback tran updatewrite
										return -106
				   					end
							end
				        end  --login
				if @fenlei='BAOSHI'
					begin    ---baoshi
						if @djdm='Temporary user'
							begin
								if @bsend=1   --包时结束
									begin
										if @tmpsurplus<=@userleft and @tmpyxx=1
											begin
												select @offopen=1
												update zhxx set yxx=0,ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@bsjssj,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
												if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
												begin
													insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
													values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@zjm)
												end 
												if @@error<>0
			                   								begin
			        	             									 rollback tran updatewrite
													return -107
				   								end
											end
										else
											begin
												if @tcfs=1
												begin
									       				 update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@bsjssj,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
												end
												else
												begin
									       				 update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@bsjssj,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
												end
												if @@error<>0
			                   								begin
			        	             									 rollback tran updatewrite
													return -108
				   								end	
											end
									end
								else   --包时未结束
									begin
										if @tcfs=1
											begin
									       			update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
											end
										else
											begin
									       			update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,zhdlsj=@rectime,js=js+@js,jysj=@rectime,zxzt=0,qydm=@dlip where zh=@zh
											end
											if @@error<>0
			                   							begin
			        	             							 rollback tran updatewrite
													return -109
				   								end	
									end
							end
						if @djdm<>'Temporary user'  and @djdm<>'Free user'
							if @bsend=1    ----包时结束
								begin
									if @hyzdjz=1
										begin
											update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,czjf=czjf+@czjf,zhdlsj=@bsjssj,jysj=@rectime,zxzt=0,qydm=@dlip,js=js+@js where zh=@zh		
										end
									else
										begin
											update zhxx set czjf=czjf+@czjf,zhdlsj=@bsjssj,jysj=@rectime,zxzt=0,qydm=@dlip,js=js+@js where zh=@zh
										end
									
								end
							else
								begin
									if @hyzdjz=1
										begin
											update zhxx set ye=@tmpsurplus,sjje=@tmpsysjje,czjf=czjf+@czjf,zhdlsj=@rectime,jysj=@rectime,zxzt=0,qydm=@dlip,js=js+@js where zh=@zh
										end
									else
										begin
											update zhxx set czjf=czjf+@czjf,zhdlsj=@rectime,jysj=@rectime,zxzt=0,qydm=@dlip,js=js+@js where zh=@zh
										end
									
								end
									if @@error<>0
			                   					begin
			        	             						 rollback tran updatewrite
										return -110
				   					end		
					end     ---baoshi
				end  --先付费
				----写帐单
				if @djdm='Temporary user'
					begin
						insert zdmx(yhbh,djdm,zh,xm,dlsj,jssj,js,zjm,zjip,dlip,dj,dw,fy,scye,lxyh,czydh,zjh,zs)
						values(@yhbh,@djdm,@zh,@xm,@dlsj,@jssj,@js,@zjm,@zjip,@dlip,@dj,@dw,@fy,@tmpye,@jzfs,@czydh,@zjh,@dlfs)
					end 
				if @djdm<>'Temporary user' 
					begin
						if @hyzdjz=1
							begin
								insert zdmx(yhbh,djdm,zh,xm,dlsj,jssj,js,zjm,zjip,dlip,dj,dw,fy,scye,lxyh,czydh,zjh,zs)
								values(@yhbh,@djdm,@zh,@xm,@dlsj,@jssj,@js,@zjm,@zjip,@dlip,@dj,@dw,@fy,@tmpye,@jzfs,@czydh,@zjh,@dlfs)
							end
						
					end 
				if @@error<>0
			                   begin
			        	              rollback tran updatewrite
					return -111
				   end
			          	   commit tran updatewrite
			   end
			else     --帐号不存在
			    begin
				return -101   ---帐号不存在
			    end
		end     --login baoshi
	if @fenlei='OPEN' or @fenlei='BSOPEN'
		begin   --open bsopen
			if exists(select zjm from zjmzh where zjm=@zh)   ---存在机器
				begin   --存在
					select @mytran=@@trancount


					if @mytran=0
				   		begin tran updatewrite
                       				else
				  		 save tran updatewrite
					if @paymode=1   --先上机后付费
						begin
							select @tmpye=0
							select @tmpsurplus=0
							select @tmpsysjje=0
							select @tmpye=ye,@tmpsjje=sjje,@tmpljyfe=yj,@tmpyxx=jz,@khsj=khsj,@tmpmfjssj=mfjssj,@tmpbs=bs  from zjmzh where zjm=@zh
							
							if @fenlei='OPEN'
									begin   ---open
										if @tmpbs=2 
											begin
												if @tmpmfjssj<=@rectime
													begin
														select @offopen=0
														update zjmzh set yj=yj+@fy,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
														if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
																return -102
				   										end
													end
												else
													begin	
														update zjmzh set yj=yj+@fy,jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
														if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
																return -102
				   										end
													end
											end
										if @tmpbs=3
									           begin
											if @tmpmfjssj<=@rectime
													begin
														select @offopen=0
														update zjmzh set yj=yj+@fy,jzsj=@rectime,js=js+@js,tcfs=@tcfs,bs=0 where zjm=@zh
														if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
																return -102
				   										end
													end
												else
													begin	
														update zjmzh set yj=yj+@fy,jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
														if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
																return -102
				   										end
													end
												
									           end				
										else
										begin
										
											
												begin
													update zjmzh set yj=yj+@fy,jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
												end
												if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
																return -102
				   										end
											
										end
									end   ---open11
								if @fenlei='BSOPEN'
									begin   ---bsopen
										if @bsend=1   ----包时结束
											
												
													begin
														update zjmzh set  yj=yj+@fy,jzsj=@bsjssj,js=js+@js,tcfs=@tcfs where zjm=@zh
														if @@error<>0
			                   											begin
			        	             												 rollback tran updatewrite
																return -102
				   											end
													end
											
										else   --包时未结束
											begin
												update zjmzh set  yj=yj+@fy,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
												if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
														return -102
				   									end
											end
									end    ---bsopen11
						end
					else    ---先付费后上机
						begin   --先付
							select @tmpye=ye,@tmpsjje=sjje,@tmpljyfe=yj,@tmpyxx=jz,@khsj=khsj,@tmpmfjssj=mfjssj,@tmpbs=bs  from zjmzh where zjm=@zh
							
							if @dqye<=@userleft
								begin
									select @tmpsurplus=0
									select @tmpsysjje=0
								end
							if @dqye>@userleft
								begin
									select @tmpsurplus=@tmpye-@fy
									if @tmpsurplus<0 
				  						 begin
											select @fy=@fy+@tmpsurplus
											select @tmpsurplus=0	
				   						end
					
										select @tmpsysjje=@tmpsjje-@fy
										if @tmpsysjje<0 
				 							begin
					        						select @tmpsysjje=0
											end	
								end 
							
								if @fenlei='OPEN'
									begin   ---open
										if @tmpbs=2 ---自由定额
											begin
												if @tmpmfjssj<=@rectime
													begin
														select @offopen=1
														update zjmzh set jz=1,ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
														update yajin set lb=2 where zjm=@zh and khsj=@khsj
														if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
														begin
															insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
															values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@hjjl)
														end
														if @@error<>0
			                   										begin
			        	             										 rollback tran updatewrite
																return -102
				   											end
													end
												else
													begin	
														update zjmzh set jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
													end
											end
										if @tmpbs=3   ----自由包时
									           begin
											if @tmpmfjssj<=@rectime and @tmpsurplus<=@userleft
													begin
														select @offopen=1
														update zjmzh set jz=1,ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
														update yajin set lb=2 where zjm=@zh and khsj=@khsj
														if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
														begin
															insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
															values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@hjjl)
														end
														if @@error<>0
			                   										begin
			        	             										 rollback tran updatewrite
																return -102
				   											end
													end
												else
													begin	
														update zjmzh set ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
													end
									           end				
										else
										begin
										if @tmpsurplus<=@userleft  and @xm<>'Free open'
											begin
												select @offopen=1
												update zjmzh set jz=1,ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
												update yajin set lb=2 where zjm=@zh and khsj=@khsj
												if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
												begin
													insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
													values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@hjjl)
												end
												if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
														return -102
				   									end
											end
										else
											begin
												if @xm='Free open'
												begin
													if @tcfs=1
														begin
															update zjmzh set ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,tcfs=@tcfs,mfjs=mfjs+@js,mfkj=0 where zjm=@zh
														end
													else
														begin	
															update zjmzh set ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,tcfs=@tcfs,mfjs=mfjs+@js where zjm=@zh
														end
												end
												else
												begin
													update zjmzh set ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,tcfs=@tcfs,js=js+@js where zjm=@zh
												end
												if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
														return -102
				   									end
											end
										end
									end   ---open
								if @fenlei='BSOPEN'
									begin   ---bsopen
										if @bsend=1   ----包时结束
											begin
												if @tmpsurplus<=@userleft 
													begin
														select @offopen=1
														update zjmzh set jz=1,ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@bsjssj,js=js+@js,tcfs=@tcfs where zjm=@zh
														update yajin set lb=2 where zjm=@zh and khsj=@khsj
														if not exists (select * from lxtk where zh=@zh and khsj=@khsj)
														begin
															insert lxtk(zh,xm,tk,yj,ss,tksj,khsj,czydh,hjjl)
															values(@zh,@xm,0,@tmpljyfe,@tmpljyfe,@rectime,@khsj,@czydh,@hjjl)
														end
														if @@error<>0
			                   											begin
			        	             												 rollback tran updatewrite
																return -102
				   											end
													end
												else
													begin
														update zjmzh set  ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@bsjssj,js=js+@js,tcfs=@tcfs where zjm=@zh
														if @@error<>0
			                   											begin
			        	             												 rollback tran updatewrite
																return -102
				   											end
													end
											end
										else   --包时未结束
											begin
												update zjmzh set  ye=@tmpsurplus,sjje=@tmpsysjje,jzsj=@rectime,js=js+@js,tcfs=@tcfs where zjm=@zh
												if @@error<>0
			                   									begin
			        	             										 rollback tran updatewrite
														return -102
				   									end
											end
									end    ---bsopen
								
						end     --先付
						begin
							insert zdmx(yhbh,djdm,zh,xm,dlsj,jssj,js,zjm,zjip,dlip,dj,dw,fy,scye,lxyh,czydh,zjh,zs)
							values(@yhbh,@djdm,@zh,@xm,@dlsj,@jssj,@js,@zjm,@zjip,@dlip,@dj,@dw,@fy,@tmpye,@jzfs,@czydh,@zjh,@dlfs)
						end 
						if @@error<>0
			                   			begin
			        	             				 rollback tran updatewrite
								return -103
				   			end
			          	  		 commit tran updatewrite
				end      --存在
			else     --不存在机器
				begin
					return -101
				end
		end      --open bsopen
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

